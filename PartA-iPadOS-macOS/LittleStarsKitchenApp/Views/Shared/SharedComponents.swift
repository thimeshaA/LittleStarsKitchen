// SharedComponents.swift
// LittleStars Kitchen – Reusable UI components

import SwiftUI

// MARK: - App Colour helpers (adaptive — NSColor on macOS, RGB/asset on iOS/visionOS)
extension Color {
    #if os(macOS)
    static let lskPrimaryBlue   = Color(nsColor: .systemBlue)
    static let lskAccentOrange  = Color(nsColor: .systemOrange)
    static let lskBackground    = Color(nsColor: .windowBackgroundColor)
    static let lskSurface       = Color(nsColor: .controlBackgroundColor)
    static let lskSuccessGreen  = Color(nsColor: .systemGreen)
    static let lskWarningOrange = Color(nsColor: .systemOrange)
    static let lskDangerRed     = Color(nsColor: .systemRed)
    static let lskTextSecondary = Color(nsColor: .secondaryLabelColor)
    // Extended colour tokens
    static let lskPrimaryGreen  = Color(nsColor: .systemGreen)
    static let lskAmber         = Color(nsColor: .systemOrange)
    static let lskDanger        = Color(nsColor: .systemRed)
    #else
    static let lskPrimaryBlue   = Color("AccentBlue")
    static let lskAccentOrange  = Color("AccentOrange")
    static let lskBackground    = Color("AppBackground")
    static let lskSurface       = Color("SurfaceWhite")
    static let lskSuccessGreen  = Color("SuccessGreen")
    static let lskWarningOrange = Color("WarningOrange")
    static let lskDangerRed     = Color("DangerRed")
    static let lskTextSecondary = Color("TextSecondary")
    // Extended colour tokens
    static let lskPrimaryGreen  = Color(red: 0.18, green: 0.72, blue: 0.42)
    static let lskAmber         = Color(red: 1.0,  green: 0.62, blue: 0.04)
    static let lskDanger        = Color(red: 0.91, green: 0.26, blue: 0.21)
    #endif
}

// MARK: - Prep Status Badge
struct PrepStatusBadge: View {
    let status: PrepStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption2)
            Text(status.rawValue)
                .font(.caption2)
                .fontWeight(.semibold)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(status.color)
        .clipShape(Capsule())
    }
}

// MARK: - Allergen Badge
struct AllergenBadge: View {
    let name: String
    var severity: AllergenSeverity? = nil

    var body: some View {
        Text(name)
            .font(.caption2)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(severity?.color ?? Color.lskWarningOrange)
            .clipShape(Capsule())
    }
}

// MARK: - Severity Badge
struct SeverityBadge: View {
    let severity: AllergenSeverity

    var body: some View {
        Text(severity.rawValue)
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(severity.color)
            .clipShape(Capsule())
    }
}

// MARK: - Nutritional Tag Badge
struct NutritionalTagBadge: View {
    let tag: NutritionalTag

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: tag.icon)
                .font(.caption2)
            Text(tag.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .foregroundStyle(tag.color)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(tag.color.opacity(0.12))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(tag.color.opacity(0.3), lineWidth: 0.5))
    }
}

// MARK: - Allergen Warning Banner
struct AllergenWarningBanner: View {
    let conflicts: [AllergenSessionEntry]
    var compact: Bool = false

    var body: some View {
        if !conflicts.isEmpty {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color.lskDangerRed)
                    .font(compact ? .subheadline : .title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Allergen Alert")
                        .font(compact ? .caption : .subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.lskDangerRed)

                    let names = conflicts.map { "\($0.childFirstName) (\($0.allergenName))" }.joined(separator: ", ")
                    Text("Affects: \(names)")
                        .font(.caption)
                        .foregroundStyle(Color.lskDangerRed.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(compact ? 8 : 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.lskDangerRed.opacity(0.08))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.lskDangerRed.opacity(0.4), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

// MARK: - Kitchen Card
struct KitchenCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .background(Color.lskSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Section Header
struct KitchenSectionHeader: View {
    let title: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 6) {
            if let icon { Image(systemName: icon).foregroundStyle(Color.lskPrimaryBlue).font(.subheadline) }
            Text(title).font(.subheadline).fontWeight(.semibold).foregroundStyle(Color.lskPrimaryBlue)
            Spacer()
        }
    }
}

// MARK: - Empty State
struct KitchenEmptyState: View {
    let icon: String; let title: String; let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 48)).foregroundStyle(Color.lskPrimaryBlue.opacity(0.3))
            Text(title).font(.title3).fontWeight(.semibold).foregroundStyle(Color.lskPrimaryBlue)
            Text(message).font(.subheadline).foregroundStyle(Color.lskTextSecondary).multilineTextAlignment(.center).padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Meal Type Icon View
struct MealTypeIcon: View {
    let mealType: MealType
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28)
                .fill(mealType.color.opacity(0.15))
                .frame(width: size, height: size)
            Image(systemName: mealType.icon)
                .font(.system(size: size * 0.42))
                .foregroundStyle(mealType.color)
        }
    }
}

// MARK: - Date helpers
extension Date {
    var shortTime: String {
        let f = DateFormatter(); f.timeStyle = .short; return f.string(from: self)
    }
}
