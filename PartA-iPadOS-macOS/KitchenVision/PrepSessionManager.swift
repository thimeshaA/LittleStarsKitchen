// PrepSessionManager.swift
// KitchenVision – Persistent prep state shared between dashboard and immersive space.

import Foundation
import Observation

@Observable
final class PrepSessionManager {

    private static let defaultsKey = "lsk.kitchenvision.dishStatuses"

    var dishStatuses: [String: PreparationStatus] = [:]

    init() {
        load()
    }

    // MARK: - Public API

    func status(for dish: String) -> PreparationStatus {
        dishStatuses[dish] ?? .notStarted
    }

    func advance(for dish: String) {
        dishStatuses[dish] = cycled(from: status(for: dish))
        save()
    }

    func reset() {
        dishStatuses = [:]
        save()
    }

    // MARK: - Private

    private func cycled(from status: PreparationStatus) -> PreparationStatus {
        switch status {
        case .notStarted: return .inProgress
        case .inProgress:  return .completed
        case .completed:   return .notStarted
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: Self.defaultsKey),
           let decoded = try? JSONDecoder().decode([String: PreparationStatus].self, from: data) {
            dishStatuses = decoded
        } else {
            // Seed from mock data on first launch
            for dish in KitchenSharedMockData.dishes {
                dishStatuses[dish.name] = dish.preparationStatus
            }
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(dishStatuses) else { return }
        UserDefaults.standard.set(data, forKey: Self.defaultsKey)
    }
}
