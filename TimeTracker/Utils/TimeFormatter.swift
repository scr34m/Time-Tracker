//
//  TimeFormatter.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import Foundation

struct TimeFormatter {
    static func formattedElapsedTimeWithSeconds(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        let seconds = Int(interval) % 60
        
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
 
    static func formattedElapsedTime(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        return String(format: "%02d:%02d", hours, minutes)
    }
    
    static func formatTimeOnly(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
