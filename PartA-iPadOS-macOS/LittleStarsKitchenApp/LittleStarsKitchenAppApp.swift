// LittleStarsKitchenApp.swift
// LittleStars Kitchen – NurseryConnect catering management for Little Stars Nursery & Daycare
// Entry point. Sets up SwiftData ModelContainer, seeds mock data on first launch.

import SwiftUI
import SwiftData

@main
struct LittleStarsKitchenAppApp: App {

    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(
                for: MealPlan.self,
                     DayPlan.self,
                     MealSlot.self,
                     Dish.self,
                     PrepLog.self,
                     DishSubstitution.self,
                     AllergenSessionEntry.self,
                     NutritionalLog.self
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        #if os(macOS)
        WindowGroup {
            MacContentView()
                .modelContainer(container)
                .onAppear { seedIfNeeded(context: container.mainContext) }
        }
        .commands {
            CommandMenu("Kitchen") {
                Button("Log Meal") {}
                    .keyboardShortcut("l", modifiers: .command)
                Button("View Analytics") {}
                    .keyboardShortcut("k", modifiers: .command)
                Button("Weekly Plan") {}
                    .keyboardShortcut("w", modifiers: .command)
                Button("Allergen Report") {}
                    .keyboardShortcut("a", modifiers: .command)
            }
        }

        // Multi-window: NutritionalLog detail / quick-entry window
        WindowGroup(id: "nutritionLog") {
            NutritionalLogWindowContent()
                .modelContainer(container)
        }
        .defaultSize(width: 700, height: 600)

        #else
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .onAppear { seedIfNeeded(context: container.mainContext) }
        }
        #endif
    }

    private func seedIfNeeded(context: ModelContext) {
        if CommandLine.arguments.contains("-resetSeedFlag") {
            try? context.delete(model: MealPlan.self)
            try? context.delete(model: AllergenSessionEntry.self)
            try? context.delete(model: NutritionalLog.self)
            try? context.save()
        }
        let mealPlanCount = (try? context.fetchCount(FetchDescriptor<MealPlan>())) ?? 0
        if mealPlanCount == 0 { MockData.seedMockData(context: context) }
        MockNutritionalLogData.seedIfNeeded(context: context)
    }
}

// MARK: - Multi-window content (macOS)
#if os(macOS)
private struct NutritionalLogWindowContent: View {
    @Query private var logs: [NutritionalLog]
    @State private var vm = NutritionalLogViewModel()
    @Environment(\.modelContext) private var context

    var body: some View {
        NutritionalLogView()
            .onAppear { vm.logs = logs }
            .onChange(of: logs) { vm.logs = $1 }
    }
}
#endif
