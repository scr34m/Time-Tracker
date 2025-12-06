//
//  TimerService.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import Foundation
import Combine

enum TimerState {
    case idle, running, paused
}

class TimerService: ObservableObject {
    @Published var elapsedTime: TimeInterval = 0
    @Published var statusBarTitle: String = ""
    @Published var state: TimerState = .idle

    private var timer: Timer?
    private var lastTime: TimeInterval = 0
    private var startTime = Date()
    private var endTime = Date()
    
    func startTimer(_ lastTime: TimeInterval) {
        self.lastTime = lastTime
        
        guard state != .running else { return }
        Task { @MainActor in
            self.updateStatusBarTitle()
            self.startTimerTick()
        }
    }
    
    func pauseTimer() {
        guard state == .running else { return }
        timer?.invalidate()
        timer = nil
        state = .paused
        endTime = Date()
    }
    
    func stopTimer() {
        Task { @MainActor in
            self.elapsedTime = 0
            self.updateStatusBarTitle()
            self.stopTimerTick()
        }
    }
    
    func getStartTime() -> Date {
        return startTime
    }
    
    func getEndTime() -> Date {
        return endTime
    }

    private func startTimerTick() {
        timer?.invalidate()
        state = .running
        startTime = Date()

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                self.elapsedTime = self.elapsedTime + 1
                self.updateStatusBarTitle()
            }
        }
    }
    
    private func stopTimerTick() {
        timer?.invalidate()
        timer = nil
        state = .idle
        endTime = Date()
    }
  
    private func updateStatusBarTitle() {
      Task { @MainActor in
          var formattedElapsedTime = ""
          if self.state != .idle {
              formattedElapsedTime = TimeFormatter.formattedElapsedTimeWithSeconds(self.lastTime + self.elapsedTime)
          }
          self.statusBarTitle = "\(formattedElapsedTime)"
      }
    }
}
