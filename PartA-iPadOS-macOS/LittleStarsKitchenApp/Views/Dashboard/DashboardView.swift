// DashboardView.swift
// LittleStars Kitchen – S01 Today's Kitchen Dashboard

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Binding var selectedTab: Int
    @Query private var plans: [MealPlan]
    @Query private var prepLogs: [PrepLog]
    @Query private var allergenEntries: [AllergenSessionEntry]
    @State private var vm = MealPlanViewModel()
    @State private var prepVM = PrepLogViewModel()
    @State private var allergenVM = AllergenViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {

                    // ── Greeting Header ──────────────────────────────
                    KitchenCard {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [Color.lskPrimaryBlue, Color.lskPrimaryBlue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 52, height: 52)
                                Image(systemName: "cooktop.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(vm.greetingText)
                                    .font(.title2).fontWeight(.bold).foregroundStyle(Color.lskPrimaryBlue)
                                Text("Little Stars Nursery & Daycare")
                                    .font(.caption).foregroundStyle(Color.lskTextSecondary)
                            }
                            Spacer()
                        }
                    }

                    // ── Quick Stats ──────────────────────────────────
                    HStack(spacing: 12) {
                        let todaySlots = vm.todayPlan(from: plans)?.sortedSlots ?? []
                        let completedCount = prepVM.todayCompletedCount(from: prepLogs)
                        let anapCount = allergenVM.anaphylacticCount(allergenEntries)

                        QuickStatKitchen(icon: "fork.knife", value: "\(completedCount)/\(todaySlots.count)", label: "Meals Served", color: Color.lskSuccessGreen)
                        QuickStatKitchen(icon: "person.fill", value: "\(allergenEntries.count)", label: "Allergen Alerts", color: anapCount > 0 ? Color.lskDangerRed : Color.lskWarningOrange)
                        QuickStatKitchen(icon: "fish.fill", value: "\(vm.weeklyOilyFishCount(from: plans))", label: "Oily Fish /wk", color: Color.teal)
                    }

                    // ── Anaphylactic Warning if any ──────────────────
                    let anapEntries = allergenEntries.filter { $0.severity == .anaphylactic }
                    if !anapEntries.isEmpty {
                        KitchenCard {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(Color.lskDangerRed)
                                        .font(.title3)
                                    Text("ANAPHYLACTIC ALERTS TODAY")
                                        .font(.caption).fontWeight(.bold).foregroundStyle(Color.lskDangerRed)
                                }
                                ForEach(anapEntries) { entry in
                                    HStack {
                                        Text("• \(entry.childFirstName)")
                                            .font(.subheadline).fontWeight(.semibold)
                                        Text("—")
                                            .foregroundStyle(Color.lskTextSecondary)
                                        Text(entry.allergenName)
                                            .font(.subheadline).foregroundStyle(Color.lskDangerRed)
                                        Spacer()
                                        SeverityBadge(severity: entry.severity)
                                    }
                                }
                            }
                        }
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.lskDangerRed.opacity(0.4), lineWidth: 1.5))
                    }

                    // ── Next Meal Card ───────────────────────────────
                    if let nextSlot = vm.nextMealSlot(from: plans) {
                        Button { selectedTab = 1 } label: {
                            KitchenCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        KitchenSectionHeader(title: "Next Up", icon: "clock.fill")
                                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(Color.lskTextSecondary)
                                    }
                                    Divider()
                                    HStack(spacing: 14) {
                                        MealTypeIcon(mealType: nextSlot.mealType, size: 48)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(nextSlot.mealType.rawValue)
                                                .font(.title3).fontWeight(.bold).foregroundStyle(Color.lskPrimaryBlue)
                                            Label(nextSlot.scheduledTime.shortTime, systemImage: "clock")
                                                .font(.caption).foregroundStyle(Color.lskTextSecondary)
                                            Text("\(nextSlot.dishes.count) dish\(nextSlot.dishes.count == 1 ? "" : "es") planned")
                                                .font(.caption).foregroundStyle(Color.lskTextSecondary)
                                        }
                                        Spacer()
                                        if nextSlot.hasAllergens {
                                            VStack(spacing: 4) {
                                                Image(systemName: "exclamationmark.triangle.fill")
                                                    .foregroundStyle(Color.lskDangerRed)
                                                Text("Allergens").font(.caption2).foregroundStyle(Color.lskDangerRed)
                                            }
                                        }
                                    }
                                    if !nextSlot.dishes.isEmpty {
                                        Text(nextSlot.dishes.map { $0.name }.joined(separator: " · "))
                                            .font(.caption).foregroundStyle(Color.lskTextSecondary).lineLimit(2)
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    // ── Today's Prep Progress ────────────────────────
                    TodayPrepProgressCard(
                        todaySlots: vm.todayPlan(from: plans)?.sortedSlots ?? [],
                        prepLogs: prepLogs,
                        onTap: { selectedTab = 2 }
                    )

                    // ── Nutritional Compliance ───────────────────────
                    NutritionalComplianceCard(vm: vm, plans: plans)

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(Color.lskBackground)
            .navigationTitle("LittleStars Kitchen")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
        }
    }
}

// MARK: - Quick Stat
struct QuickStatKitchen: View {
    let icon: String; let value: String; let label: String; let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.title3).foregroundStyle(color)
            Text(value).font(.title3).fontWeight(.bold).foregroundStyle(Color.primary)
            Text(label).font(.caption2).foregroundStyle(Color.lskTextSecondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.lskSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Today Prep Progress Card
struct TodayPrepProgressCard: View {
    let todaySlots: [MealSlot]
    let prepLogs: [PrepLog]
    let onTap: () -> Void

    private func logFor(_ slot: MealSlot) -> PrepLog? {
        prepLogs.first { $0.mealSlotID == slot.id && Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        Button(action: onTap) {
            KitchenCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        KitchenSectionHeader(title: "Today's Prep", icon: "pencil.and.list.clipboard")
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(Color.lskTextSecondary)
                    }
                    Divider()
                    if todaySlots.isEmpty {
                        Text("No meal plan for today.").font(.subheadline).foregroundStyle(Color.lskTextSecondary)
                    } else {
                        HStack(spacing: 16) {
                            ForEach(todaySlots) { slot in
                                VStack(spacing: 6) {
                                    MealTypeIcon(mealType: slot.mealType, size: 32)
                                    let log = logFor(slot)
                                    let status = log?.status ?? .notStarted
                                    Image(systemName: status.icon)
                                        .font(.caption)
                                        .foregroundStyle(status.color)
                                    Text(slot.mealType.rawValue.components(separatedBy: " ").first ?? "")
                                        .font(.caption2)
                                        .foregroundStyle(Color.lskTextSecondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Nutritional Compliance Card
struct NutritionalComplianceCard: View {
    let vm: MealPlanViewModel
    let plans: [MealPlan]

    var body: some View {
        KitchenCard {
            VStack(alignment: .leading, spacing: 12) {
                KitchenSectionHeader(title: "This Week's Nutrition", icon: "chart.bar.fill")
                Divider()
                HStack(spacing: 20) {
                    NutriStat(value: vm.weeklyOilyFishCount(from: plans), label: "Oily Fish", target: 1, color: Color.teal, icon: "fish.fill")
                    NutriStat(value: vm.weeklyRedMeatCount(from: plans), label: "Red Meat", target: 3, color: Color.red, icon: "fork.knife")
                    NutriStat(value: vm.weeklyFruitVegCount(from: plans), label: "Fruit & Veg", target: 25, color: Color.green, icon: "leaf.fill")
                }
            }
        }
    }
}

struct NutriStat: View {
    let value: Int; let label: String; let target: Int; let color: Color; let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(color).font(.subheadline)
            Text("\(value)").font(.title3).fontWeight(.bold).foregroundStyle(value >= target ? Color.lskSuccessGreen : Color.lskDangerRed)
            Text(label).font(.caption2).foregroundStyle(Color.lskTextSecondary).multilineTextAlignment(.center)
            Text("min \(target)").font(.caption2).foregroundStyle(Color.lskTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
