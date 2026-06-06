// KitchenChartsView.swift
// LittleStars Kitchen – macOS Kitchen Analytics with 3 Swift Charts.
// All charts use real SwiftData NutritionalLog records. Title: "Kitchen Analytics".

#if os(macOS)
import SwiftUI
import SwiftData
import Charts

struct KitchenChartsView: View {
    @Query(sort: \NutritionalLog.date, order: .forward) private var logs: [NutritionalLog]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {

                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Label("Kitchen Analytics", systemImage: "chart.bar.fill")
                        .font(.largeTitle).fontWeight(.bold)
                    Text("Nutritional compliance data from SwiftData records — last 7 days")
                        .font(.subheadline).foregroundStyle(Color.lskTextSecondary)
                }
                .padding(.bottom, 4)

                // MARK: Chart 1 — Weekly Calorie Coverage
                chartCard(
                    title: "Weekly Calorie Coverage",
                    subtitle: "Calories served per meal service per day. Red rule = FSA daily minimum 1400 kcal."
                ) {
                    Chart {
                        ForEach(calorieSeries) { item in
                            BarMark(
                                x: .value("Day", item.dayAbbrev),
                                y: .value("Calories", item.calories)
                            )
                            .foregroundStyle(by: .value("Service", item.service))
                        }
                        // FSA daily minimum rule
                        RuleMark(y: .value("FSA Minimum", 1400))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 3]))
                            .foregroundStyle(Color.lskDanger)
                            .annotation(position: .trailing, alignment: .leading) {
                                Text("FSA min 1400").font(.caption2).foregroundStyle(Color.lskDanger)
                            }
                    }
                    .chartXAxisLabel("Day of Week")
                    .chartYAxisLabel("Calories (kcal)")
                    .chartLegend(position: .top)
                    .frame(height: 220)
                }

                // MARK: Chart 2 — EYFS Compliance Rate (red/amber/green zones)
                chartCard(
                    title: "EYFS Compliance Rate",
                    subtitle: "Daily EYFS compliance percentage. Green ≥ 80 %, Amber 60–79 %, Red < 60 %."
                ) {
                    Chart {
                        ForEach(complianceSeries) { item in
                            BarMark(
                                x: .value("Day", item.dayAbbrev),
                                y: .value("Compliance %", item.compliancePercent)
                            )
                            .foregroundStyle(complianceBarColor(item.compliancePercent))
                            .annotation(position: .top) {
                                Text("\(Int(item.compliancePercent))%")
                                    .font(.caption2)
                                    .foregroundStyle(Color.primary)
                            }
                        }
                    }
                    .chartXAxisLabel("Day of Week")
                    .chartYAxisLabel("Compliance (%)")
                    .chartYScale(domain: 0...100)
                    .frame(height: 200)
                }

                // MARK: Chart 3 — Nutrient Coverage
                chartCard(
                    title: "Nutrient Coverage",
                    subtitle: "Number of meal services per day that included each nutrient category."
                ) {
                    Chart {
                        ForEach(nutrientSeries) { item in
                            PointMark(
                                x: .value("Day", item.dayAbbrev),
                                y: .value("Nutrient", item.nutrient)
                            )
                            .foregroundStyle(by: .value("Nutrient", item.nutrient))
                            .symbolSize(Double(max(item.count, 1)) * 120)
                        }
                    }
                    .chartXAxisLabel("Day of Week")
                    .chartYAxisLabel("Nutrient Category")
                    .chartLegend(position: .trailing)
                    .frame(height: 220)
                }

                Spacer(minLength: 24)
            }
            .padding(24)
        }
        .background(Color.lskBackground)
        .navigationTitle("Kitchen Analytics")
    }

    // MARK: - Chart card wrapper
    @ViewBuilder
    private func chartCard<C: View>(title: String, subtitle: String, @ViewBuilder chart: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline).foregroundStyle(Color.primary)
                Text(subtitle).font(.caption).foregroundStyle(Color.lskTextSecondary)
            }
            chart()
        }
        .padding(16)
        .background(Color.lskSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
    }

    // MARK: - Data series (real SwiftData records)

    struct CaloriePoint: Identifiable {
        let id = UUID()
        let dayAbbrev: String; let calories: Int; let service: String
    }

    var calorieSeries: [CaloriePoint] {
        let fmt = DateFormatter(); fmt.dateFormat = "EEE"
        return last7DaysLogs().map { log in
            CaloriePoint(
                dayAbbrev: fmt.string(from: log.date),
                calories: log.caloriesServed,
                service: log.mealService.rawValue
            )
        }
    }

    struct CompliancePoint: Identifiable {
        let id = UUID()
        let dayAbbrev: String; let compliancePercent: Double
    }

    var complianceSeries: [CompliancePoint] {
        let fmt = DateFormatter(); fmt.dateFormat = "EEE"
        let cal = Calendar.current
        let byDay = Dictionary(grouping: last7DaysLogs()) { cal.startOfDay(for: $0.date) }
        return byDay.map { (day, dayLogs) in
            let pct = dayLogs.isEmpty ? 0.0 : Double(dayLogs.filter { $0.meetsEYFSGuidelines }.count) / Double(dayLogs.count) * 100
            return CompliancePoint(dayAbbrev: fmt.string(from: day), compliancePercent: pct)
        }.sorted { $0.dayAbbrev < $1.dayAbbrev }
    }

    struct NutrientPoint: Identifiable {
        let id = UUID()
        let dayAbbrev: String; let nutrient: String; let count: Int
    }

    var nutrientSeries: [NutrientPoint] {
        let fmt = DateFormatter(); fmt.dateFormat = "EEE"
        let cal = Calendar.current
        let byDay = Dictionary(grouping: last7DaysLogs()) { cal.startOfDay(for: $0.date) }
        var result: [NutrientPoint] = []
        for (day, dayLogs) in byDay {
            let dayStr = fmt.string(from: day)
            result.append(NutrientPoint(dayAbbrev: dayStr, nutrient: "Oily Fish",    count: dayLogs.filter { $0.oilyFishServed }.count))
            result.append(NutrientPoint(dayAbbrev: dayStr, nutrient: "Red Meat",     count: dayLogs.filter { $0.redMeatServed }.count))
            result.append(NutrientPoint(dayAbbrev: dayStr, nutrient: "Fresh Produce",count: dayLogs.filter { $0.freshFruitOrVegServed }.count))
            result.append(NutrientPoint(dayAbbrev: dayStr, nutrient: "Dairy",        count: dayLogs.filter { $0.dairyServed }.count))
        }
        return result
    }

    private func last7DaysLogs() -> [NutritionalLog] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return logs.filter { $0.date >= cutoff }
    }

    private func complianceBarColor(_ pct: Double) -> Color {
        if pct >= 80 { return Color.lskPrimaryGreen }
        if pct >= 60 { return Color.lskAmber }
        return Color.lskDanger
    }
}
#endif
