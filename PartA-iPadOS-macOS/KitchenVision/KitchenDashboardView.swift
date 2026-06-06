// KitchenDashboardView.swift
// KitchenVision – Scene 1: Morning briefing glass panel (visionOS).

import SwiftUI

struct KitchenDashboardView: View {
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @Environment(\.openWindow) private var openWindow
    @Environment(PrepSessionManager.self) private var prepSession

    @State private var isPrepSpaceOpen = false
    @State private var isOpening = false

    private let dishes             = KitchenSharedMockData.dishes
    private let allergenCount      = KitchenSharedMockData.allergenAlertCount
    private let yesterdayCompliance = KitchenSharedMockData.yesterdayCompliancePercentage
    private let firstService       = KitchenSharedMockData.todaysFirstMealService

    private var readyCount: Int {
        dishes.filter { prepSession.status(for: $0.name) == .completed }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // MARK: Header
            VStack(alignment: .leading, spacing: 6) {
                Text("KITCHEN BRIEFING")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .tracking(2)
                Text(Date(), style: .date)
                    .font(.title3)
                    .opacity(0.7)
            }

            Divider()
                .padding(.vertical, 16)

            // MARK: First Service
            VStack(alignment: .leading, spacing: 6) {
                Text("First Service Today")
                    .font(.caption)
                    .textCase(.uppercase)
                    .opacity(0.6)
                Label {
                    Text(firstService.rawValue)
                        .font(.system(size: 28, weight: .semibold))
                } icon: {
                    Image(systemName: firstService.icon)
                        .font(.system(size: 24))
                }
            }
            .padding(.vertical, 12)

            Spacer()

            // MARK: Stat chips — live prep count from PrepSessionManager
            HStack(spacing: 16) {
                BriefingChip(
                    icon: "fork.knife",
                    value: "\(readyCount) / \(dishes.count)",
                    label: "Dishes Ready",
                    color: readyCount == dishes.count ? .green : .white
                )
                BriefingChip(
                    icon: "exclamationmark.triangle.fill",
                    value: "\(allergenCount)",
                    label: "Allergen Alerts",
                    color: allergenCount > 0 ? .red : .white
                )
                BriefingChip(
                    icon: "chart.bar.fill",
                    value: "\(yesterdayCompliance)%",
                    label: "Yesterday's\nCompliance",
                    color: yesterdayCompliance >= 80 ? .green : .orange
                )
            }

            Spacer()
        }
        .padding(36)
        .cornerRadius(28)
        .glassBackgroundEffect()
        // Ornament buttons — no glassBackgroundEffect inside ornament (causes hit-test blocking)
        .ornament(attachmentAnchor: .scene(.bottom)) {
            HStack(spacing: 16) {
                if isPrepSpaceOpen {
                    Button("Close Briefing") {
                        Task {
                            await dismissImmersiveSpace()
                            isPrepSpaceOpen = false
                        }
                    }
                    .buttonStyle(.bordered)
                } else {
                    Button("Start Prep Briefing") {
                        isOpening = true
                        Task {
                            defer { isOpening = false }
                            let result = await openImmersiveSpace(id: "MealPrepSpace")
                            if case .opened = result { isPrepSpaceOpen = true }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isOpening)
                }

                Button {
                    openWindow(id: "nutrition")
                } label: {
                    Label("View Nutrition", systemImage: "chart.bar.doc.horizontal")
                        .font(.body.weight(.semibold))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            }
            .padding(16)
        }
        .navigationTitle("Kitchen Briefing")
    }
}

// MARK: - Briefing Stat Chip
struct BriefingChip: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.12))
        )
    }
}
