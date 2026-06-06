// KitchenSection.swift
// LittleStars Kitchen – Navigation section enumeration for macOS sidebar

import Foundation

// MARK: - Kitchen Section (macOS sidebar navigation — 7 cases)
enum KitchenSection: String, CaseIterable, Codable {
    case dashboard      = "Dashboard"
    case weeklyPlan     = "Weekly Plan"
    case prepLog        = "Prep Log"
    case allergenReport = "Allergen Report"
    case nutritionLog   = "Nutrition Log"
    case charts         = "Analytics"
    case staffProfile   = "Staff Profile"

    var icon: String {
        switch self {
        case .dashboard:      return "house.fill"
        case .weeklyPlan:     return "calendar"
        case .prepLog:        return "pencil.and.list.clipboard"
        case .allergenReport: return "exclamationmark.triangle.fill"
        case .nutritionLog:   return "fork.knife.circle.fill"
        case .charts:         return "chart.bar.fill"
        case .staffProfile:   return "person.fill"
        }
    }
}
