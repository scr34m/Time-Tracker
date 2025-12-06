//
//  WebhookService.swift
//  TimeTracker
//
//  Created by Győrvári Gábor on 2025. 12. 06..
//

import Foundation
import Combine

enum WebhookEvent: String, CaseIterable {
    case entryCreated = "entry_created"
    case entryDeleted = "entry_deleted"
    case timeEntryStarted = "time_entry_started"
    case timeEntryStopped = "time_entry_stopped"
}

enum WebhookDeliveryError: Error, LocalizedError {
    case invalidURL
    case httpError(Int)
    case networkError(Error)
    case invalidSecret
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid webhook URL"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidSecret:
            return "Invalid webhook secret"
        }
    }
}

class NetworkClient {
    private let session = URLSession.shared
    
    func performRequest(_ request: URLRequest) async throws -> HTTPURLResponse {
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WebhookDeliveryError.networkError(URLError(.badServerResponse))
        }
        
        return httpResponse
    }
}

class WebhookService: ObservableObject {
    private let deliveryQueue = DispatchQueue(label: "webhook.delivery", qos: .background)
    private let networkClient = NetworkClient()
    private var settings = SettingsStore.shared
    
    func triggerWebhook(event: WebhookEvent, data: Any) async {
        let payload = createWebhookPayload(event: event, data: data)
        deliveryQueue.async { [weak self] in
            guard let self = self else { return }
            Task {
                await self.performDelivery(payload: payload, attempt: 0)
            }
        }
    }
    
    private func createWebhookPayload(event: WebhookEvent, data: Any) -> String {
        let payload: [String: Any] = [
            "event": event.rawValue,
            "timestamp": ISO8601DateFormatter().string(from: Date()),
            "data": convertToSerializableData(data)
        ]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payload)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
            return jsonString
        } catch {
            return "{}"
        }
    }
    
    private func performDelivery(payload: String, attempt: Int) async {
        do {
            let request = try createWebhookRequest(payload: payload)
            let response = try await networkClient.performRequest(request)
            if response.statusCode < 200 || response.statusCode > 300 {
                print("Request failed with status code: \(response.statusCode)")
                throw WebhookDeliveryError.httpError(response.statusCode)
            }
            print("Delivery succeeded")
        } catch {
            if attempt + 1 < settings.webhookRetryAttempts {
                try? await Task.sleep(nanoseconds: UInt64(settings.webhookRetryAttempts))
                return await performDelivery(payload: payload, attempt: attempt + 1)
            } else {
                print("Max retry attempts reached")
            }
        }
    }
    
    private func createWebhookRequest(payload: String) throws -> URLRequest {
        guard let url = URL(string: settings.webhookUrl) else {
            throw WebhookDeliveryError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("TimeTracker/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = TimeInterval(settings.webhookTimeout) / 1000.0
                
        request.httpBody = payload.data(using: .utf8)
        
        return request
    }
    
    private func calculateNextRetry(attempt: Int) -> Date {
        let delay = pow(2.0, Double(attempt)) * 60 // Exponential backoff in minutes
        return Date().addingTimeInterval(delay * 60)
    }
    
    private func convertToSerializableData(_ data: Any) -> Any {
        if let item = data as? Item {
            let itemPayload: [String: Any] = [
                "id": item.id.uuidString,
                "name": item.name,
                "tags": item.tags,
            ]
            return itemPayload
        }
        if let item = data as? ItemTimeEntry {
            let itemPayload: [String: Any] = [
                "id": item.id.uuidString,
                "start_time": ISO8601DateFormatter().string(from: item.startTime),
                "end_time": item.endTime.map { ISO8601DateFormatter().string(from: $0) } ?? ""
            ]
            return itemPayload
        }
        return String(describing: data)
    }
}
