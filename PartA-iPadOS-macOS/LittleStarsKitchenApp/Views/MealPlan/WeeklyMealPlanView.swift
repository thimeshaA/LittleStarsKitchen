// WeeklyMealPlanView.swift
// LittleStars Kitchen – S02 Weekly Meal Plan + S03 Meal Plan Detail

import SwiftUI
import SwiftData

struct WeeklyMealPlanView: View {
    @Query private var plans: [MealPlan]
    @Query private var allergenEntries: [AllergenSessionEntry]
    @State private var vm = MealPlanViewModel()
    @State private var allergenVM = AllergenViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Day selector
                DaySelectorBar(selectedDay: $vm.selectedDay)

                // Nutritional summary bar
                if let plan = plans.first {
                    NutritionalSummaryBar(vm: vm, plans: [plan])
                }

                // Meal slot list
                let dayPlan = vm.dayPlan(from: plans)

                if let dayPlan {
                    let slots = dayPlan.sortedSlots
                    if slots.isEmpty {
                        KitchenEmptyState(icon: "calendar.badge.exclamationmark", title: "No Meals Planned", message: "No meal plan has been set for \(vm.formattedSelectedDay).")
                    } else {
                        List {
                            ForEach(slots) { slot in
                                NavigationLink(destination: MealPlanDetailView(slot: slot, allergenEntries: allergenEntries)) {
                                    MealSlotCard(slot: slot, allergenEntries: allergenEntries, allergenVM: allergenVM)
                                }
                                .listRowBackground(Color.lskSurface)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .background(Color.lskBackground)
                    }
                } else {
                    KitchenEmptyState(icon: "calendar.badge.exclamationmark", title: "No Meal Plan Found", message: "The meal plan for this week hasn't been loaded. Restart the app to seed data.")
                }
            }
            .background(Color.lskBackground)
            .navigationTitle("Weekly Meal Plan")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
        }
    }
}

// MARK: - Day Selector Bar
struct DaySelectorBar: View {
    @Binding var selectedDay: DayOfWeek

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(DayOfWeek.allCases, id: \.self) { day in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { selectedDay = day }
                    } label: {
                        VStack(spacing: 2) {
                            Text(day.short)
                                .font(.caption)
                                .fontWeight(selectedDay == day ? .bold : .regular)
                                .foregroundStyle(selectedDay == day ? .white : Color.lskPrimaryBlue)
                            if day == DayOfWeek.today {
                                Circle().fill(selectedDay == day ? .white : Color.lskAccentOrange).frame(width: 4, height: 4)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(selectedDay == day ? Color.lskPrimaryBlue : Color.lskSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color.lskSurface)
        .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)
    }
}

// MARK: - Nutritional Summary Bar
struct NutritionalSummaryBar: View {
    let vm: MealPlanViewModel
    let plans: [MealPlan]

    var body: some View {
        HStack(spacing: 0) {
            let fish = vm.weeklyOilyFishCount(from: plans)
            let meat = vm.weeklyRedMeatCount(from: plans)
            let fv   = vm.weeklyFruitVegCount(from: plans)

            NutriPill(icon: "fish.fill",   label: "Oily Fish \(fish)/1", met: fish >= 1, color: Color.teal)
            Divider().frame(height: 20).padding(.horizontal, 8)
            NutriPill(icon: "fork.knife",  label: "Red Meat \(meat)/3",  met: meat >= 1 && meat <= 3, color: Color.red)
            Divider().frame(height: 20).padding(.horizontal, 8)
            NutriPill(icon: "leaf.fill",   label: "F&V \(fv)",           met: fv >= 15, color: Color.green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.lskBackground)
    }
}

struct NutriPill: View {
    let icon: String; let label: String; let met: Bool; let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.caption2).foregroundStyle(color)
            Text(label).font(.caption2).foregroundStyle(met ? Color.lskSuccessGreen : Color.lskDangerRed).fontWeight(met ? .regular : .semibold)
            Image(systemName: met ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.caption2).foregroundStyle(met ? Color.lskSuccessGreen : Color.lskDangerRed)
        }
    }
}

// MARK: - Meal Slot Card (list row)
struct MealSlotCard: View {
    let slot: MealSlot
    let allergenEntries: [AllergenSessionEntry]
    let allergenVM: AllergenViewModel

    private var slotConflicts: [AllergenSessionEntry] {
        slot.dishes.flatMap { allergenVM.conflicts(for: $0, in: allergenEntries, mealType: slot.mealType) }
    }

    var body: some View {
        HStack(spacing: 12) {
            MealTypeIcon(mealType: slot.mealType, size: 44)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(slot.mealType.rawValue)
                        .font(.subheadline).fontWeight(.semibold).foregroundStyle(Color.primary)
                    Spacer()
                    Label(slot.scheduledTime.shortTime, systemImage: "clock")
                        .font(.caption).foregroundStyle(Color.lskTextSecondary)
                }
                Text(slot.dishes.map { $0.name }.joined(separator: " · "))
                    .font(.caption).foregroundStyle(Color.lskTextSecondary).lineLimit(2)

                // Allergen + nutritional tag summary
                let uniqueAllergens = slot.allDeclaredAllergens
                if !uniqueAllergens.isEmpty || !slotConflicts.isEmpty {
                    HStack(spacing: 4) {
                        if !slotConflicts.isEmpty {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption2).foregroundStyle(Color.lskDangerRed)
                            Text("\(slotConflicts.count) child alert\(slotConflicts.count == 1 ? "" : "s")")
                                .font(.caption2).foregroundStyle(Color.lskDangerRed).fontWeight(.semibold)
                        } else if !uniqueAllergens.isEmpty {
                            Image(systemName: "exclamationmark.circle")
                                .font(.caption2).foregroundStyle(Color.lskWarningOrange)
                            Text("\(uniqueAllergens.count) allergen\(uniqueAllergens.count == 1 ? "" : "s")")
                                .font(.caption2).foregroundStyle(Color.lskWarningOrange)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

// MARK: - Meal Plan Detail View (S03)
struct MealPlanDetailView: View {
    let slot: MealSlot
    let allergenEntries: [AllergenSessionEntry]
    @State private var allergenVM = AllergenViewModel()

    private var slotConflicts: [AllergenSessionEntry] {
        slot.dishes.flatMap { allergenVM.conflicts(for: $0, in: allergenEntries, mealType: slot.mealType) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // Header
                KitchenCard {
                    HStack(spacing: 14) {
                        MealTypeIcon(mealType: slot.mealType, size: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(slot.mealType.rawValue)
                                .font(.title3).fontWeight(.bold).foregroundStyle(Color.lskPrimaryBlue)
                            Label(slot.scheduledTime.shortTime, systemImage: "clock")
                                .font(.caption).foregroundStyle(Color.lskTextSecondary)
                            Text("\(slot.dishes.count) dish\(slot.dishes.count == 1 ? "" : "es") planned")
                                .font(.caption).foregroundStyle(Color.lskTextSecondary)
                        }
                        Spacer()
                    }
                }

                // Allergen warning for this slot
                AllergenWarningBanner(conflicts: slotConflicts)

                // Dishes
                KitchenCard {
                    VStack(alignment: .leading, spacing: 14) {
                        KitchenSectionHeader(title: "Dishes", icon: "list.bullet.rectangle")
                        Divider()
                        ForEach(slot.dishes) { dish in
                            DishDetailRow(
                                dish: dish,
                                conflicts: allergenVM.conflicts(for: dish, in: allergenEntries, mealType: slot.mealType)
                            )
                            if dish.id != slot.dishes.last?.id { Divider().padding(.leading, 8) }
                        }
                    }
                }

                // Allergen declarations summary
                let allAllergens = slot.allDeclaredAllergens
                if !allAllergens.isEmpty {
                    KitchenCard {
                        VStack(alignment: .leading, spacing: 10) {
                            KitchenSectionHeader(title: "Allergens Declared in This Service", icon: "exclamationmark.triangle.fill")
                            Divider()
                            FlowLayout(items: allAllergens) { allergen in
                                AllergenBadge(name: allergen)
                            }
                        }
                    }
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .background(Color.lskBackground)
        .navigationTitle(slot.mealType.rawValue)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

// MARK: - Dish Detail Row
struct DishDetailRow: View {
    let dish: Dish
    let conflicts: [AllergenSessionEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: conflicts.isEmpty ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(conflicts.isEmpty ? Color.lskSuccessGreen : Color.lskDangerRed)
                    .font(.subheadline)
                Text(dish.name)
                    .font(.subheadline)
                    .fontWeight(conflicts.isEmpty ? .regular : .semibold)
                    .foregroundStyle(Color.primary)
            }
            if !dish.nutritionalTags.isEmpty {
                FlowLayout(items: dish.nutritionalTags) { tag in NutritionalTagBadge(tag: tag) }
            }
            if !dish.declaredAllergens.isEmpty {
                HStack {
                    Text("Contains:").font(.caption2).foregroundStyle(Color.lskTextSecondary)
                    FlowLayout(items: dish.declaredAllergens) { allergen in
                        AllergenBadge(name: allergen, severity: conflicts.first(where: { $0.allergenName.lowercased() == allergen.lowercased() })?.severity)
                    }
                }
            }
            if !conflicts.isEmpty {
                Text("Affected: \(conflicts.map { $0.childFirstName }.joined(separator: ", "))")
                    .font(.caption).foregroundStyle(Color.lskDangerRed).fontWeight(.medium)
            }
        }
    }
}

// MARK: - Simple Flow Layout
struct FlowLayout<Item: Hashable, ItemView: View>: View {
    let items: [Item]
    @ViewBuilder let itemView: (Item) -> ItemView

    var body: some View {
        var rows: [[Item]] = [[]]
        // Simple approximation — in a real app use a proper flow layout
        for item in items {
            rows[rows.count - 1].append(item)
            if rows[rows.count - 1].count > 3 { rows.append([]) }
        }
        return AnyView(VStack(alignment: .leading, spacing: 4) {
            ForEach(rows.indices, id: \.self) { i in
                HStack(spacing: 4) {
                    ForEach(rows[i], id: \.self) { item in itemView(item) }
                }
            }
        })
    }
}
