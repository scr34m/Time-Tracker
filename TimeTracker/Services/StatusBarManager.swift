//
//  StatusBarManager.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 07..
//

import Foundation
import AppKit
import SwiftUI
import Combine

class StatusBarManager: NSObject, ObservableObject, NSPopoverDelegate {
    private var statusItem: NSStatusItem?
    private var cancellables = Set<AnyCancellable>()
    private var timerService: TimerService?
    private var sessionManager: SessionManager?
    private var autoStartService: AutoStartService?
    private var menuBarView: NSHostingView<MenuBarView>?
    private var popover: NSPopover?
    
    override init() {
        super.init()
        setupStatusBar()
    }
    
    func setSessionManager(_ sessionManager: SessionManager) {
        self.sessionManager = sessionManager
        setTimerService(sessionManager.timerService)
    }

    func setTimerService(_ timerService: TimerService) {
        self.timerService = timerService
        
        // Observe timer changes and update status bar
        timerService.$statusBarTitle
            .receive(on: DispatchQueue.main)
            .sink { [weak self] title in
                self?.updateStatusBarTitle(title)
            }
            .store(in: &cancellables)
        
        // Observe timer state changes and update icon
        timerService.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.updateStatusBarIcon()
            }
            .store(in: &cancellables)
    }
    
    func setAutoStartService(_ autoStartService: AutoStartService) {
        self.autoStartService = autoStartService
    }
    
    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.title = ""
            button.image = createCustomStatusBarIcon(isTimerRunning: false)
            button.image?.isTemplate = true
            button.target = self
            button.action = #selector(statusBarButtonClicked)
        }
    }
    
    private func createCustomStatusBarIcon(isTimerRunning: Bool = false) -> NSImage? {
        let systemSymbolName = isTimerRunning ? "stopwatch.fill" : "stopwatch"
        return NSImage(systemSymbolName: systemSymbolName, accessibilityDescription: "Time Tracker")
    }
    
    
    private func updateStatusBarTitle(_ title: String) {
        DispatchQueue.main.async {
            self.statusItem?.button?.title = title
        }
    }
    
    @objc private func statusBarButtonClicked() {
        if let popover = popover, popover.isShown {
            popover.performClose(nil)
        } else {
            showPopover()
        }
    }
    
    private func updateStatusBarIcon() {
        DispatchQueue.main.async {
            let isTimerRunning = self.timerService?.state == .running
            let newIcon = self.createCustomStatusBarIcon(isTimerRunning: isTimerRunning)
            self.statusItem?.button?.image = newIcon
            self.statusItem?.button?.image?.isTemplate = true
        }
    }
    
    private func showPopover() {
        guard let button = statusItem?.button else { return }
        
        // Close existing popover if any
        if let existingPopover = popover, existingPopover.isShown {
            existingPopover.performClose(nil)
        }
        
        let newPopover = NSPopover()
        newPopover.contentSize = NSSize(width: 350, height: 400)
        newPopover.behavior = .transient
        newPopover.animates = true
        
        let menuBarView = MenuBarView()
            .environmentObject(sessionManager ?? SessionManager())
            .environmentObject(autoStartService ?? AutoStartService())
        
        let hostingView = NSHostingView(rootView: menuBarView)
        newPopover.contentViewController = NSViewController()
        newPopover.contentViewController?.view = hostingView
        
        newPopover.delegate = self
        
        self.popover = newPopover
        
        newPopover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }
}
