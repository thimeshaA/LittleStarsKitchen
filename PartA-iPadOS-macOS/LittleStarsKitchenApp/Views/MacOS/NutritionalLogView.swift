// NutritionalLogView.swift
// LittleStars Kitchen – macOS Nutritional Compliance Logger screen.
// Includes: Picker, DatePicker, Stepper, Slider, Toggles, TextField,
// Form+Section, coloured card List, contextMenu, Menu, compliance banners.

#if os(macOS)
import SwiftUI
import SwiftData

struct NutritionalLogView: View {
    @Query(sort: \NutritionalLog.date, order: .reverse) private var allLogs: [NutritionalLog]
    @State private var vm = NutritionalLogViewModel()
    @Environment(\.modelContext) private var context
    @State private var showEntryForm = false

    var body: some View {
        HSplitView {
            // MARK: Left — entry form
            entryFormPanel
                .frame(minWidth: 280, maxWidth: 340)

            // MARK: Right — log list
            logListPanel
        }
        .navigationTitle("Nutrition Log")
        .onAppear { vm.logs = allLogs }
        .onChange(of: allLogs) { vm.logs = $1 }
    }

    // MARK: - Entry Form Panel
    private var entryFormPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // Smart compliance banners
                if vm.weeklyComplianceRate >= 0.8 {
                    complianceBanner(
                        icon: "checkmark.shield.fill",
                        message: "Weekly compliance ≥ 80% — Great work!",
                        color: Color.lskPrimaryGreen
                    )
                }
                if vm.oilyFishDaysThisWeek < 2 && vm.isWednesdayOrLater {
                    complianceBanner(
                        icon: "fish.fill",
                        message: "Oily fish served < 2 days this week — add to a service",
                        color: Color.lskAmber
                    )
                }

                Form {
                    // Meal service picker (segmented)
                    Section("Meal Service") {
                        Picker("Service", selection: $vm.selectedMealService) {
                            ForEach(MealService.allCases, id: \.self) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                        .pickerStyle(.segmented)

                        // Date picker
                        DatePicker(
                            "Date",
                            selection: Binding(
                                get: { vm.selectedDate ?? Date() },
                                set: { vm.selectedDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                    }

                    // Calories slider
                    Section("Calories Served") {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Calories")
                                Spacer()
                                Text("\(vm.caloriesInput) kcal").fontWeight(.semibold)
                            }
                            Slider(value: $vm.caloriesInputDouble, in: 0...800, step: 10)
                                .tint(Color.lskPrimaryGreen)
                        }

                        // Days to show stepper
                        Stepper("Show last \(vm.daysToShow) day\(vm.daysToShow == 1 ? "" : "s")",
                                value: $vm.daysToShow, in: 1...30)
                    }

                    // Nutrition booleans
                    Section("FSA / EYFS Nutrients") {
                        Toggle("Oily Fish Served", isOn: $vm.oilyFishServed)
                        Toggle("Red Meat Served", isOn: $vm.redMeatServed)
                        Toggle("Fresh Fruit or Veg Served", isOn: $vm.freshFruitOrVegServed)
                        Toggle("Dairy Served", isOn: $vm.dairyServed)
                    }

                    // Notes
                    Section("Staff Notes") {
                        TextField("Optional notes…", text: $vm.staffNotes, axis: .vertical)
                            .lineLimit(3...6)
                    }

                    // Actions
                    Section {
                        Button {
                            vm.addLog(context: context)
                        } label: {
                            Label("Save Log", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.lskPrimaryGreen)
                        Button {
                            vm.markAllLogged(context: context)
                        } label: {
                            Label("Mark All Logged", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)                    }

                    // Quick Log menu
                    Section {
                        Menu {
                            ForEach(MealService.allCases, id: \.self) { service in
                                Button(service.rawValue) {
                                    vm.selectedMealService = service
                                    vm.freshFruitOrVegServed = true
                                    vm.caloriesInput = [350, 120, 480, 180][MealService.allCases.firstIndex(of: service) ?? 0]
                                    vm.addLog(context: context)
                                }
                            }
                        } label: {
                            Label("Quick Log…", systemImage: "bolt.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderless)                    }
                }
                .formStyle(.grouped)
            }
        }
        .background(Color.lskBackground)
    }

    // MARK: - Log List Panel
    private var logListPanel: some View {
        VStack(spacing: 0) {
            // Filter bar
            HStack(spacing: 12) {
                Picker("Filter", selection: $vm.selectedService) {
                    Text("All Services").tag(MealService?.none)
                    ForEach(MealService.allCases, id: \.self) { s in
                        Text(s.rawValue).tag(Optional(s))
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 200)

                Spacer()

                Text("\(vm.filteredLogs.count) entries")
                    .font(.caption)
                    .foregroundStyle(Color.lskTextSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.lskSurface)

            Divider()

            if vm.filteredLogs.isEmpty {
                KitchenEmptyState(icon: "chart.bar.fill",
                                  title: "No Logs",
                                  message: "No nutritional logs match the current filter.")
            } else {
                List {
                    ForEach(vm.filteredLogs) { log in
                        NutritionalLogCard(log: log)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowBackground(Color.clear)
                            .contextMenu {
                                Button("Mark as Logged") {
                                    log.loggedByStaff = true
                                    log.loggedAt = Date()
                                    try? context.save()
                                }
                                Divider()
                                Button("Delete", role: .destructive) {
                                    vm.deleteLog(log, context: context)
                                }
                            }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(Color.lskBackground)
            }
        }
    }

    private func complianceBanner(icon: String, message: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(color)
            Text(message).font(.caption).foregroundStyle(color)
            Spacer()
        }
        .padding(10)
        .background(color.opacity(0.1))
        .overlay(Rectangle().frame(height: 2).foregroundStyle(color), alignment: .bottom)
    }
}

// MARK: - Coloured Card Row
struct NutritionalLogCard: View {
    let log: NutritionalLog

    private var borderColor: Color {
        if log.meetsEYFSGuidelines { return Color.lskPrimaryGreen }
        if log.caloriesServed > 0  { return Color.lskAmber }
        return Color.lskDanger
    }

    var body: some View {
        HStack(spacing: 0) {
            // Left compliance border
            Rectangle()
                .fill(borderColor)
                .frame(width: 4)
                .clipShape(RoundedRectangle(cornerRadius: 2))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: log.mealService.icon)
                        .foregroundStyle(borderColor)
                        .font(.subheadline)
                    Text(log.mealService.rawValue).font(.subheadline).fontWeight(.semibold)
                    Spacer()
                    Text(log.date, style: .date).font(.caption).foregroundStyle(Color.lskTextSecondary)
                    if log.meetsEYFSGuidelines {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.lskPrimaryGreen)
                    }
                }

                HStack(spacing: 12) {
                    Label("\(log.caloriesServed) kcal", systemImage: "flame.fill")
                    if log.oilyFishServed   { Label("Fish", systemImage: "fish.fill") }
                    if log.freshFruitOrVegServed { Label("F&V", systemImage: "leaf.fill") }
                    if log.dairyServed      { Label("Dairy", systemImage: "cup.and.saucer.fill") }
                }
                .font(.caption)
                .foregroundStyle(Color.lskTextSecondary)

                if log.loggedByStaff {
                    Label("Logged", systemImage: "person.fill.checkmark")
                        .font(.caption2)
                        .foregroundStyle(Color.lskPrimaryGreen)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Spacer(minLength: 0)
        }
        .background(Color.lskSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)    }
}
#endif
