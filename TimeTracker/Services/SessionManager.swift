//
//  SessoinManager.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import Foundation
import Combine

class SessionManager: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    private let webhookService = WebhookService()

    let timerService = TimerService()
    let store: ItemStore
    var activeItem: Item?
    
    @Published var state: TimerState = .idle
    @Published var currentElapsedTime: TimeInterval = 0
    @Published var elapsedTime: TimeInterval = 0
    @Published var items: [Item] = []
    
    init() {
        store = ItemStore.shared
        setupBindings()
    }
    
    init(previewItemStore: ItemStore) {
        store = previewItemStore
        setupBindings()
    }
    
    private func setupBindings() {
        store.$items.assign(to: &$items)

        timerService.$elapsedTime
            .receive(on: DispatchQueue.main)
            .sink { [weak self] time in
                self?.currentElapsedTime = time
            }
            .store(in: &cancellables)
        
        timerService.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.state = state
            }
            .store(in: &cancellables)
    }
    
    
    func createItem(name: String, tags: String) -> Item {
        let item = store.addItem(name: name, tags: tags)

        Task {
            await webhookService.triggerWebhook(event: .entryCreated, data: item)
        }
        
        return item
    }
    
    func deleteItem(item: Item) {
        store.delItem(item.id)

        Task {
            await webhookService.triggerWebhook(event: .entryDeleted, data: item)
        }
    }
    
    func start(item: Item) {
        activeItem = item
       
        timerService.startTimer(activeItem!.totalElapsedTime)
        
        Task {
            await webhookService.triggerWebhook(event: .timeEntryStarted, data: ItemTimeEntry(id: item.id, startTime: timerService.getStartTime()))
        }
    }
    
    func pause() {
        guard state == .running else { return }
        timerService.pauseTimer()

        if let item = activeItem {
            Task {
                await webhookService.triggerWebhook(event: .timeEntryStopped, data: ItemTimeEntry(id: item.id, startTime: timerService.getStartTime(), endTime: timerService.getEndTime()))
            }
        }
    }
    
    func resume() {
        guard state == .paused else { return }
        timerService.startTimer(activeItem!.totalElapsedTime)

        if let item = activeItem {
            Task {
                await webhookService.triggerWebhook(event: .timeEntryStarted, data: ItemTimeEntry(id: item.id, startTime: timerService.getStartTime()))
            }
        }
    }
    
    func end() {
        timerService.stopTimer()

        if var item = activeItem {
            item.totalElapsedTime += currentElapsedTime

            store.updateItem(item)

            Task {
                await webhookService.triggerWebhook(event: .timeEntryStopped, data: ItemTimeEntry(id: item.id, startTime: timerService.getStartTime(), endTime: timerService.getEndTime()))
            }
        }

        activeItem = nil
    }
    
}
