// PrepLogListView.swift
// LittleStars Kitchen – S04 Meal Preparation Logger

import SwiftUI
import SwiftData

struct PrepLogListView: View {
    @Query private var plans: [MealPlan]
    @Query private var prepLogs: [PrepLog]
    @Query private var allergenEntries: [AllergenSessionEntry]
    @State private var vm = MealPlanViewModel()
    @State private var prepVM = PrepLogViewModel()
    @State private var allergenVM = AllergenViewModel()

    var body: some View {
        NavigationStack {
            Group {
                let todaySlots = vm.todayPlan(from: plans)?.sortedSlots ?? []

                if todaySlots.isEmpty {
                    KitchenEmptyState(
                        icon: "pencil.and.list.clipboard",
                        title: "No Meals Today",
                        message: "No meal plan found for today. Check the Weekly Plan tab."
                    )
                } else {
                    List {
                        Section {
                            ForEach(todaySlots) { slot in
                                let existingLog = prepVM.existingLog(for: slot.id, from: prepLogs)
                                PrepLogRow(
                                    slot: slot,
                                    existingLog: existingLog,
                                    onTap: { prepVM.openForm(for: slot, existingLog: existingLog) }
                                )
                                .listRowBackground(Color.lskSurface)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            }
                        } header: {
                            let completed = prepVM.todayCompletedCount(from: prepLogs)
                            Text("Today's Services — \(completed) of \(todaySlots.count) served")
                                .font(.subheadline).fontWeight(.semibold)
                                .foregroundStyle(Color.lskPrimaryBlue).textCase(nil)
                        }
                    }
                    #if os(iOS)
                    .listStyle(.insetGrouped)
                    #else
                    .listStyle(.inset)
                    #endif
                    .scrollContentBackground(.hidden)
                    .background(Color.lskBackground)
                }
            }
            .background(Color.lskBackground)
            .navigationTitle("Prep Logger")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .sheet(isPresented: $prepVM.showPrepForm) {
                if let slotID = prepVM.selectedSlotID,
                   let todaySlots = vm.todayPlan(from: plans)?.sortedSlots,
                   let slot = todaySlots.first(where: { $0.id == slotID }) {
                    let existingLog = prepVM.existingLog(for: slot.id, from: prepLogs)
                    PrepLogFormSheet(
                        slot: slot,
                        existingLog: existingLog,
                        allergenEntries: allergenEntries,
                        prepVM: $prepVM,
                        allergenVM: allergenVM
                    )
                }
            }
        }
    }
}

// MARK: - Prep Log Row
struct PrepLogRow: View {
    let slot: MealSlot
    let existingLog: PrepLog?
    let onTap: () -> Void

    private var status: PrepStatus { existingLog?.status ?? .notStarted }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                MealTypeIcon(mealType: slot.mealType, size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(slot.mealType.rawValue)
                            .font(.subheadline).fontWeight(.semibold).foregroundStyle(Color.primary)
                        Spacer()
                        PrepStatusBadge(status: status)
                    }
                    Label(slot.scheduledTime.shortTime, systemImage: "clock")
                        .font(.caption).foregroundStyle(Color.lskTextSecondary)

                    if let log = existingLog, !log.preparedDishNames.isEmpty {
                        Text("Prepared: \(log.preparedDishNames.joined(separator: ", "))")
                            .font(.caption).foregroundStyle(Color.lskTextSecondary).lineLimit(1)
                    } else {
                        Text(slot.dishes.map { $0.name }.joined(separator: " · "))
                            .font(.caption).foregroundStyle(Color.lskTextSecondary).lineLimit(1)
                    }

                    if let log = existingLog, !log.substitutions.isEmpty {
                        Label("\(log.substitutions.count) substitution\(log.substitutions.count == 1 ? "" : "s")", systemImage: "arrow.left.arrow.right")
                            .font(.caption2).foregroundStyle(Color.lskWarningOrange)
                    }
                }
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("prepLogRow")
        .buttonStyle(.plain)
    }
}

// MARK: - Prep Log Form Sheet
struct PrepLogFormSheet: View {
    let slot: MealSlot
    let existingLog: PrepLog?
    let allergenEntries: [AllergenSessionEntry]
    @Binding var prepVM: PrepLogViewModel
    let allergenVM: AllergenViewModel
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    private var slotConflicts: [AllergenSessionEntry] {
        slot.dishes.flatMap { allergenVM.conflicts(for: $0, in: allergenEntries, mealType: slot.mealType) }
    }

    var body: some View {
        NavigationStack {
            Form {

                // Allergen warning — always at top if conflicts exist
                if !slotConflicts.isEmpty {
                    Section {
                        AllergenWarningBanner(conflicts: slotConflicts)
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                // Dish checklist
                Section {
                    ForEach(slot.dishes) { dish in
                        let isChecked = prepVM.preparedDishNames.contains(dish.name)
                        Button {
                            prepVM.toggleDish(dish.name)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(isChecked ? Color.lskSuccessGreen : Color.secondary)
                                    .font(.title3)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(dish.name)
                                        .font(.subheadline)
                                        .foregroundStyle(Color.primary)
                                    if !dish.declaredAllergens.isEmpty {
                                        Text("Contains: \(dish.declaredAllergens.joined(separator: ", "))")
                                            .font(.caption2)
                                            .foregroundStyle(Color.lskWarningOrange)
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Mark Dishes as Prepared")
                }

                // Substitutions
                Section {
                    ForEach(prepVM.substitutions) { sub in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(sub.originalDishName).strikethrough().foregroundStyle(Color.lskTextSecondary).font(.subheadline)
                                Image(systemName: "arrow.right").font(.caption).foregroundStyle(Color.lskTextSecondary)
                                Text(sub.substituteDishName).font(.subheadline).fontWeight(.semibold)
                            }
                            Text("Reason: \(sub.reason)").font(.caption).foregroundStyle(Color.lskTextSecondary)
                        }
                    }
                    .onDelete { idx in prepVM.substitutions.remove(atOffsets: idx) }

                    Button { prepVM.showAddSubstitution = true } label: {
                        Label("Add Substitution", systemImage: "plus.circle.fill")
                            .foregroundStyle(Color.lskPrimaryBlue)
                    }
                } header: { Text("Substitutions") }

                // Notes
                Section {
                    TextField("Any additional notes (optional)...", text: $prepVM.notes, axis: .vertical)
                        .lineLimit(3...5)
                } header: { Text("Notes") }

                // Error
                if let err = prepVM.errorMessage {
                    Section {
                        Label(err, systemImage: "exclamationmark.circle.fill").foregroundStyle(Color.lskDangerRed).font(.caption)
                    }
                    .listRowBackground(Color.clear)
                }

                // Actions
                Section {
                    Button {
                        prepVM.saveLog(for: slot, existingLog: existingLog, context: context, markServed: false)
                    } label: {
                        Label("Save Progress", systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundStyle(Color.lskPrimaryBlue)
                    }

                    Button {
                        prepVM.saveLog(for: slot, existingLog: existingLog, context: context, markServed: true)
                    } label: {
                        Label("Mark as Served ✓", systemImage: "checkmark.seal.fill")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .fontWeight(.semibold)
                            .foregroundStyle(prepVM.canMarkAsServed ? .white : Color.lskTextSecondary)
                    }
                    .accessibilityLabel("Mark as Served")
                    .accessibilityIdentifier("markAsServedButton")
                    .listRowBackground(prepVM.canMarkAsServed ? Color.lskSuccessGreen : Color.lskSurface)
                    .disabled(!prepVM.canMarkAsServed)
                }
            }
            .navigationTitle(slot.mealType.rawValue)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $prepVM.showAddSubstitution) {
                AddSubstitutionSheet(prepVM: $prepVM)
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - Add Substitution Sheet
struct AddSubstitutionSheet: View {
    @Binding var prepVM: PrepLogViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Original Dish (being replaced)") {
                    TextField("e.g. Salmon fishcakes", text: $prepVM.newOriginalDish)
                        .autocorrectionDisabled()
                }
                Section("Substitute Dish (what was served instead)") {
                    TextField("e.g. Tuna pasta", text: $prepVM.newSubstituteDish)
                        .autocorrectionDisabled()
                }
                Section("Reason for Substitution") {
                    TextField("e.g. Salmon out of stock", text: $prepVM.newSubstituteReason)
                }
                if let err = prepVM.errorMessage {
                    Section {
                        Label(err, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.lskDangerRed).font(.caption)
                    }
                }
            }
            .navigationTitle("Add Substitution")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if prepVM.addSubstitution() { dismiss() }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
