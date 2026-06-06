// AllergenReportView.swift
// LittleStars Kitchen – S05 Allergen Session Report

import SwiftUI
import SwiftData

struct AllergenReportView: View {
    @Query private var allergenEntries: [AllergenSessionEntry]
    @State private var vm = AllergenViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                // Meal filter picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All Services", isSelected: vm.selectedMealFilter == nil) {
                            vm.selectedMealFilter = nil
                        }
                        ForEach(MealType.allCases, id: \.self) { mealType in
                            FilterChip(
                                label: mealType.rawValue,
                                icon: mealType.icon,
                                color: mealType.color,
                                isSelected: vm.selectedMealFilter == mealType
                            ) {
                                vm.selectedMealFilter = mealType
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color.lskSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)

                let filtered = vm.filtered(allergenEntries)

                if filtered.isEmpty {
                    KitchenEmptyState(
                        icon: "checkmark.shield.fill",
                        title: "No Allergen Alerts",
                        message: "No allergen alerts for the selected meal service."
                    )
                    .navigationTitle("Allergen Report")
                    #if os(iOS)
                    .navigationBarTitleDisplayMode(.large)
                    #endif
                } else {
                    List {
                        // Stats row
                        Section {
                            AllergenStatsRow(entries: filtered)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets())
                        }

                        // Anaphylactic first
                        let anap = filtered.filter { $0.severity == .anaphylactic }
                        if !anap.isEmpty {
                            Section {
                                ForEach(anap) { entry in AllergenSessionRow(entry: entry) }
                            } header: {
                                Text("⚠ ANAPHYLACTIC")
                                    .font(.caption).fontWeight(.bold)
                                    .foregroundStyle(Color.lskDangerRed).textCase(nil)
                            }
                        }

                        // Allergy
                        let allergy = filtered.filter { $0.severity == .allergy }
                        if !allergy.isEmpty {
                            Section {
                                ForEach(allergy) { entry in AllergenSessionRow(entry: entry) }
                            } header: {
                                Text("Allergy")
                                    .font(.caption).fontWeight(.bold)
                                    .foregroundStyle(Color.orange).textCase(nil)
                            }
                        }

                        // Intolerance
                        let intol = filtered.filter { $0.severity == .intolerance }
                        if !intol.isEmpty {
                            Section {
                                ForEach(intol) { entry in AllergenSessionRow(entry: entry) }
                            } header: {
                                Text("Intolerance")
                                    .font(.caption).fontWeight(.bold)
                                    .foregroundStyle(Color.lskWarningOrange).textCase(nil)
                            }
                        }

                        // Privacy notice
                        Section {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "lock.shield.fill")
                                    .foregroundStyle(Color.lskPrimaryBlue)
                                Text("This list shows first names only. Full child records are accessible only to authorised keyworkers and managers, in accordance with UK GDPR data minimisation principles.")
                                    .font(.caption2)
                                    .foregroundStyle(Color.lskTextSecondary)
                            }
                        }
                        .listRowBackground(Color.lskSurface.opacity(0.6))
                    }
                    #if os(iOS)
                    .listStyle(.insetGrouped)
                    #else
                    .listStyle(.inset)
                    #endif
                    .scrollContentBackground(.hidden)
                    .background(Color.lskBackground)
                    .navigationTitle("Allergen Report")
                    #if os(iOS)
                    .navigationBarTitleDisplayMode(.large)
                    #endif
                }
            }
            .background(Color.lskBackground)
        }
    }
}

// MARK: - Allergen Stats Row
struct AllergenStatsRow: View {
    let entries: [AllergenSessionEntry]

    var body: some View {
        HStack(spacing: 12) {
            let anapCount  = entries.filter { $0.severity == .anaphylactic }.count
            let allergyCount = entries.filter { $0.severity == .allergy }.count
            let intolCount = entries.filter { $0.severity == .intolerance }.count

            AllergenStatTile(count: anapCount,    label: "Anaphylactic", color: Color.lskDangerRed)
            AllergenStatTile(count: allergyCount, label: "Allergy",      color: Color.orange)
            AllergenStatTile(count: intolCount,   label: "Intolerance",  color: Color.lskWarningOrange)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

struct AllergenStatTile: View {
    let count: Int; let label: String; let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)").font(.title2).fontWeight(.bold).foregroundStyle(count > 0 ? color : Color.lskTextSecondary)
            Text(label).font(.caption2).foregroundStyle(Color.lskTextSecondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(count > 0 ? color.opacity(0.08) : Color.lskSurface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(count > 0 ? color.opacity(0.3) : Color.clear, lineWidth: 1))
    }
}

// MARK: - Allergen Session Row
struct AllergenSessionRow: View {
    let entry: AllergenSessionEntry

    var body: some View {
        HStack(spacing: 12) {
            // Severity colour indicator
            RoundedRectangle(cornerRadius: 3)
                .fill(entry.severity.color)
                .frame(width: 4)
                .frame(height: 48)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.childFirstName)
                        .font(.subheadline).fontWeight(.bold).foregroundStyle(Color.primary)
                    Spacer()
                    SeverityBadge(severity: entry.severity)
                }
                Text(entry.allergenName)
                    .font(.subheadline).foregroundStyle(entry.severity.color)

                // Applicable meal services
                let services = entry.applicableMealTypes.map { $0.rawValue }.joined(separator: " · ")
                Text(services)
                    .font(.caption2).foregroundStyle(Color.lskTextSecondary)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let label: String
    var icon: String? = nil
    var color: Color = Color.lskPrimaryBlue
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 4) {
                if let icon { Image(systemName: icon).font(.caption) }
                Text(label).font(.caption).fontWeight(isSelected ? .semibold : .regular)
            }
            .foregroundStyle(isSelected ? .white : color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? color : color.opacity(0.1))
            .clipShape(Capsule())
        }
    }
}
