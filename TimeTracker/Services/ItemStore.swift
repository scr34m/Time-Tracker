//
//  ItemStore.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import Foundation
import Combine

struct ItemTimeEntry: Codable, Identifiable {
    let id: UUID
    let startTime: Date
    var endTime: Date?
    
    init(id: UUID, startTime: Date) {
        self.id = id
        self.startTime = startTime
    }
    
    init(id: UUID, startTime: Date, endTime: Date) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
    }
}

struct Item: Codable, Identifiable {
    let id: UUID
    var name: String
    var tags: String
    var totalElapsedTime: TimeInterval
    
    init(name: String, tags: String) {
        self.id = UUID()
        self.name = name
        self.tags = tags
        self.totalElapsedTime = 0
    }
}

class ItemStore: ObservableObject {
    static let shared = ItemStore()
    
    @Published var items: [Item] = []
    
    private let fileURL: URL?
    
    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.fileURL = documents.appendingPathComponent("time_tracker.json")
        loadItems()
    }
    
    init(previewItems: [Item]) {
        self.fileURL = nil
        self.items = previewItems
    }
    
    func loadItems() {
        guard let url = fileURL else {
            return
        }
        
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([Item].self, from: data)
            self.items = decoded
        } catch {
            print("Failed to load items:", error)
        }
    }
    
    func saveItems() {
        guard let url = fileURL else {
            return
        }
        
        do {
            let data = try JSONEncoder().encode(items)
            try data.write(to: url, options: [.atomicWrite])
        } catch {
            print("Failed to save items:", error)
        }
    }
    
    func addItem(name: String, tags: String) -> Item {
        let item = Item(name: name, tags: tags)
        items.append(item)
        saveItems()
        return item
    }
    
    func updateItem(_ item: Item) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
            saveItems()
        }
    }
    
    func getItem(_ id: UUID) -> Item? {
        if let index = items.firstIndex(where: { $0.id == id }) {
            return items[index]
        }
        return nil
    }
    
    func delItem(_ id: UUID) {
        items.removeAll { $0.id == id }
        saveItems()
    }
}
