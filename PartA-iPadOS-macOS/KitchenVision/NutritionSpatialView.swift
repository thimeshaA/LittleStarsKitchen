// NutritionSpatialView.swift
// KitchenVision – Scene 3: Nutritional compliance spatial window (visionOS).

import SwiftUI
import Charts

struct NutritionSpatialView: View {
    private let logs = KitchenSharedMockData.nutritionalLogs
    private let allDays: [Date] = {
        let cal = Calendar.current
        return (0..<7).compactMap { cal.date(byAdding: .day, value: -$0, to: cal.startOfDay(for: Date())) }.reversed()
    }()

    @State private var selectedDayIndex: Int = 6   // today
    @State private var selectedService: MealService? = nil

    private var selectedDay: Date { allDays[min(selectedDayIndex, allDays.count - 1)] }

    private var todayLogs: [MockNutritionalLog] {
        logs.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDay) }
    }

    private var filteredLogs: [MockNutritionalLog] {
        guard let s = selectedService else { return todayLogs }
        return todayLogs.filter { $0.mealService == s }
    }

    private var oilyFishDaysThisWeek: Int {
        let cal = Calendar.current
        let start = cal.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let oily = logs.filter { $0.oilyFishServed && $0.date >= start }
        return Set(oily.map { cal.startOfDay(for: $0.date) }).count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Title
                Text("Nutritional Compliance")
                    .font(.largeTitle).fontWeight(.bold)

                // Amber banner
                if oilyFishDaysThisWeek < 2 {
                    HStack(spacing: 10) {
                        Image(systemName: "fish.fill").foregroundStyle(.orange)
                        Text("Oily fish served only \(oilyFishDaysThisWeek) day(s) this week — target ≥ 2 days")
                            .font(.caption)
                    }
                    .padding(10)
                    .background(.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.orange.opacity(0.5), lineWidth: 1))
                }

                // Day picker
                Picker("Day", selection: $selectedDayIndex) {
                    ForEach(allDays.indices, id: \.self) { i in
                        Text(allDays[i].formatted(.dateTime.weekday(.abbreviated)))
                            .tag(i)
                    }
                }
                .pickerStyle(.segmented)

                // Service filter
                Picker("Service", selection: $selectedService) {
                    Text("All").tag(MealService?.none)
                    ForEach(MealService.allCases, id: \.self) { s in
                        Text(s.rawValue).tag(Optional(s))
                    }
                }
                .pickerStyle(.menu)

                // MARK: Horizontal Bar Chart (y = mealService, x = caloriesServed)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Calories by Service")
                        .font(.headline)
                    Chart {
                        ForEach(chartData) { item in
                            BarMark(
                                x: .value("Calories", item.calories),
                                y: .value("Service", item.service)
                            )
                            .foregroundStyle(by: .value("Service", item.service))
                        }
                    }
                    .chartXAxisLabel("Calories (kcal)")
                    .chartYAxisLabel("Meal Service")
                    .chartLegend(.hidden)
                    .frame(height: 130)
                }
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Compliance summary row
                HStack(spacing: 20) {
                    SpatialCompliancePill(
                        icon: "fish.fill",
                        label: "Oily fish days",
                        value: "\(oilyFishDaysThisWeek)",
                        color: oilyFishDaysThisWeek >= 2 ? .green : .orange
                    )
                    SpatialCompliancePill(
                        icon: "leaf.fill",
                        label: "Fresh produce days",
                        value: "\(freshProduceDaysThisWeek)",
                        color: .green
                    )
                }

                // Scrollable log list
                Text("Today's Logs").font(.headline)

                if filteredLogs.isEmpty {
                    Text("No logs for this day.").font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(filteredLogs) { log in
                        SpatialLogRow(log: log)
                    }
                }

                Spacer(minLength: 20)
            }
            .padding(20)
        }
        .glassBackgroundEffect()
        .navigationTitle("Nutritional Compliance")
    }

    private var chartData: [SpatialCalorieItem] {
        let base = logs.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDay) }
        let src = selectedService == nil ? base : base.filter { $0.mealService == selectedService }
        return src.map { SpatialCalorieItem(service: $0.mealService.rawValue, calories: $0.caloriesServed) }
    }

    private var freshProduceDaysThisWeek: Int {
        let cal = Calendar.current
        let start = cal.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let fresh = logs.filter { $0.freshFruitOrVegServed && $0.date >= start }
        return Set(fresh.map { cal.startOfDay(for: $0.date) }).count
    }
}

// MARK: - Supporting types
struct SpatialCalorieItem: Identifiable {
    let id = UUID(); let service: String; let calories: Int
}

struct SpatialCompliancePill: View {
    let icon: String; let label: String; let value: String; let color: Color
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(.headline).fontWeight(.bold)
                Text(label).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct SpatialLogRow: View {
    let log: MockNutritionalLog
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(log.meetsGuidelines ? Color.green : Color.orange)
                .frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(log.mealService.rawValue).font(.subheadline).fontWeight(.semibold)
                HStack(spacing: 8) {
                    Text("\(log.caloriesServed) kcal").font(.caption).foregroundStyle(.secondary)
                    if log.oilyFishServed   { Image(systemName: "fish.fill").font(.caption2) }
                    if log.freshFruitOrVegServed { Image(systemName: "leaf.fill").font(.caption2) }
                }
            }
            Spacer()
            // First name only — GDPR
            Text(log.staffFirstName).font(.caption2).foregroundStyle(.secondary)
            Image(systemName: log.meetsGuidelines ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(log.meetsGuidelines ? .green : .orange)
        }
        .padding(.vertical, 6)
    }
}
