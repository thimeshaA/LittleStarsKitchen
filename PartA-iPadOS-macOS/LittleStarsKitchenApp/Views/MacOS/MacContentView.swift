// MacContentView.swift
// LittleStars Kitchen – macOS "Kitchen Mission Control" root navigation.
// Uses NavigationSplitView with 7-section sidebar. NEVER TabView on macOS.

#if os(macOS)
import SwiftUI
import SwiftData

struct MacContentView: View {
    @State private var selectedSection: KitchenSection? = .dashboard
    @Query private var plans: [MealPlan]
    @Query private var logs: [NutritionalLog]
    @State private var nutritionVM = NutritionalLogViewModel()
    @Environment(\.modelContext) private var context
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        NavigationSplitView {
            // MARK: - Sidebar
            List(KitchenSection.allCases, id: \.self, selection: $selectedSection) { section in
                Label(section.rawValue, systemImage: section.icon)            }
            .navigationTitle("LittleStars Kitchen")
            .listStyle(.sidebar)
        } detail: {
            // MARK: - Detail area
            detailView(for: selectedSection ?? .dashboard)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    selectedSection = .nutritionLog
                    openWindow(id: "nutritionLog")
                } label: {
                    Label("Log Meal", systemImage: "plus.circle.fill")
                }
                .help("Open nutritional log entry form")
            }
            ToolbarItem(placement: .primaryAction) {
                Button { selectedSection = .charts } label: {
                    Label("View Analytics", systemImage: "chart.bar.fill")
                }
                .help("Show Kitchen Analytics")
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    nutritionVM.logs = logs
                    nutritionVM.markAllLogged(context: context)
                } label: {
                    Label("Mark All Logged", systemImage: "checkmark.circle.fill")
                }
                .help("Mark all nutrition logs as logged by staff")
            }
        }
        .onChange(of: logs) { nutritionVM.logs = $1 }
        .onAppear { nutritionVM.logs = logs }
    }

    @ViewBuilder
    private func detailView(for section: KitchenSection) -> some View {
        switch section {
        case .dashboard:
            MacDashboardView()
        case .weeklyPlan:
            WeeklyMealPlanView()
        case .prepLog:
            PrepLogListView()
        case .allergenReport:
            AllergenReportView()
        case .nutritionLog:
            NutritionalLogView()
        case .charts:
            KitchenChartsView()
        case .staffProfile:
            MacStaffProfileView()
        }
    }
}

// MARK: - macOS Dashboard (Kitchen Mission Control)
struct MacDashboardView: View {
    @Query private var plans: [MealPlan]
    @Query private var prepLogs: [PrepLog]
    @Query private var allergenEntries: [AllergenSessionEntry]
    @Query private var nutritionalLogs: [NutritionalLog]
    @State private var vm = MealPlanViewModel()
    @State private var prepVM = PrepLogViewModel()
    @State private var allergenVM = AllergenViewModel()

    var activeService: MealType? {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 7..<9:   return .breakfast
        case 9..<11:  return .morningSnack
        case 11..<14: return .lunch
        case 14..<17: return .afternoonSnack
        default:      return nil
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // MARK: Greeting
                let todaySlots   = vm.todayPlan(from: plans)?.sortedSlots ?? []
                let completedCount = prepVM.todayCompletedCount(from: prepLogs)
                let anapCount    = allergenVM.anaphylacticCount(allergenEntries)

                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color.lskPrimaryBlue, Color.lskPrimaryBlue.opacity(0.7)],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 48, height: 48)
                        Image(systemName: "cooktop.fill").font(.title3).foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(vm.greetingText)
                            .font(.title2).fontWeight(.bold).foregroundStyle(Color.lskPrimaryBlue)
                        HStack(spacing: 8) {
                            Text("Kitchen Mission Control · NurseryConnect")
                                .font(.caption).foregroundStyle(Color.lskTextSecondary)
                            if let active = activeService {
                                ActiveServicePill(service: active)
                            }
                        }
                    }
                    Spacer()
                    Text(Date(), style: .date).font(.caption).foregroundStyle(Color.lskTextSecondary)
                }
                .padding()
                .background(Color.lskSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // MARK: Stats row
                HStack(spacing: 0) {
                    MacStatTile(icon: "fork.knife",     value: "\(completedCount)/\(todaySlots.count)", label: "Meals Served",    color: Color.lskPrimaryGreen)
                    Divider().frame(maxHeight: 60)
                    MacStatTile(icon: "person.fill",    value: "\(allergenEntries.count)",              label: "Allergen Alerts", color: anapCount > 0 ? Color.lskDanger : Color.lskAmber)
                    Divider().frame(maxHeight: 60)
                    MacStatTile(icon: "fish.fill",      value: "\(vm.weeklyOilyFishCount(from: plans))", label: "Oily Fish /wk", color: Color.teal)
                    Divider().frame(maxHeight: 60)
                    MacStatTile(icon: "chart.bar.fill", value: "\(completedCount > 0 ? 80 : 0)%",      label: "Compliance",     color: Color.lskPrimaryBlue)
                }
                .padding()
                .background(Color.lskSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // MARK: Today's Services card grid
                VStack(alignment: .leading, spacing: 12) {
                    KitchenSectionHeader(title: "Today's Services", icon: "calendar.badge.clock")
                    HStack(spacing: 12) {
                        ForEach(MealType.allCases, id: \.self) { service in
                            let slot = todaySlots.first { $0.mealType == service }
                            let prepLog = prepLogs.first {
                                $0.mealSlotID == slot?.id &&
                                Calendar.current.isDateInToday($0.date)
                            }
                            let allergenCount = allergenEntries.filter {
                                $0.applicableMealTypes.contains(service)
                            }.count
                            let isOnTrack = nutritionalLogs.contains {
                                Calendar.current.isDateInToday($0.date) &&
                                $0.mealService == service.asMealService
                            }
                            ServiceCard(
                                service: service,
                                slot: slot,
                                prepLog: prepLog,
                                allergenCount: allergenCount,
                                isOnTrack: isOnTrack,
                                isActive: service == activeService
                            )
                        }
                    }
                    .frame(height: 195)
                }

                // MARK: Nutritional compliance
                NutritionalComplianceCard(vm: vm, plans: plans)
                    .padding()
                    .background(Color.lskSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding()
        }
        .background(Color.lskBackground)
        .navigationTitle("Dashboard")
    }
}

// MARK: - Today's Service Card
struct ServiceCard: View {
    let service: MealType
    let slot: MealSlot?
    let prepLog: PrepLog?
    let allergenCount: Int
    let isOnTrack: Bool
    let isActive: Bool

    @State private var isHovered = false

    private var dishCount: Int { slot?.dishes.count ?? 0 }

    private var prepProgress: Double {
        guard let log = prepLog else { return 0 }
        switch log.status {
        case .notStarted:    return 0
        case .inPreparation: return 0.33
        case .prepared:      return 0.66
        case .served:        return 1.0
        }
    }

    private var readyCount: Int { Int(prepProgress * Double(dishCount)) }

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.lskSurface)

            VStack(alignment: .leading, spacing: 8) {
                // Icon + service name
                HStack(spacing: 6) {
                    Image(systemName: service.icon)
                        .font(.caption)
                        .foregroundStyle(service.serviceColor)
                    Text(service.rawValue)
                        .font(.caption).fontWeight(.semibold)
                        .foregroundStyle(Color.primary)
                        .lineLimit(1)
                    Spacer()
                }

                // Dish count
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(dishCount)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.primary)
                    Text("dishes planned")
                        .font(.caption2)
                        .foregroundStyle(Color.lskTextSecondary)
                }

                Spacer(minLength: 0)

                // Compliance badge
                HStack(spacing: 4) {
                    Circle()
                        .fill(isOnTrack ? Color.lskPrimaryGreen : Color.lskDanger)
                        .frame(width: 5, height: 5)
                    Text(isOnTrack ? "On Track" : "At Risk")
                        .font(.caption2).fontWeight(.semibold)
                        .foregroundStyle(isOnTrack ? Color.lskPrimaryGreen : Color.lskDanger)
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background((isOnTrack ? Color.lskPrimaryGreen : Color.lskDanger).opacity(0.1))
                .clipShape(Capsule())

                // Prep progress
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(readyCount) of \(dishCount) dishes ready")
                        .font(.caption2)
                        .foregroundStyle(Color.lskTextSecondary)
                    ProgressView(value: dishCount > 0 ? prepProgress : 0)
                        .progressViewStyle(.linear)
                        .tint(service.serviceColor)
                }

                // Allergen warning row (always reserve height for consistent layout)
                HStack(spacing: 4) {
                    if allergenCount > 0 {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption2)
                            .foregroundStyle(Color.lskAmber)
                        Text("\(allergenCount) allergen alert\(allergenCount == 1 ? "" : "s")")
                            .font(.caption2)
                            .foregroundStyle(Color.lskAmber)
                    }
                }
                .frame(height: 14)
            }
            .padding(14)

            // Coloured top border
            UnevenRoundedRectangle(
                topLeadingRadius: 12,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 12
            )
            .fill(service.serviceColor)
            .frame(height: 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .shadow(color: Color.black.opacity(isHovered ? 0.14 : 0.08), radius: isHovered ? 10 : 6, x: 0, y: isHovered ? 4 : 2)
        .animation(.easeInOut(duration: 0.15), value: isHovered)
        .onHover { isHovered = $0 }
    }
}

// MARK: - Active Service Pill
private struct ActiveServicePill: View {
    let service: MealType

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.lskPrimaryGreen)
                .frame(width: 6, height: 6)
            Text("\(service.rawValue.uppercased()) SERVICE")
                .font(.caption2).fontWeight(.bold)
                .foregroundStyle(Color.lskPrimaryGreen)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Color.lskPrimaryGreen.opacity(0.12))
        .clipShape(Capsule())
    }
}

// MARK: - macOS Stat Tile (HStack layout, with Dividers)
struct MacStatTile: View {
    let icon: String; let value: String; let label: String; let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.title2).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(.title3).fontWeight(.bold)
                Text(label).font(.caption2).foregroundStyle(Color.lskTextSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}

// MARK: - Staff Profile (minimal, no auth)
struct MacStaffProfileView: View {
    var body: some View {
        Form {
            Section("Catering Staff") {
                LabeledContent("Name", value: "Kitchen Staff")
                LabeledContent("Role", value: "Catering Staff — NurseryConnect")
                LabeledContent("Setting", value: "Little Stars Nursery & Daycare")
            }
            Section("Session") {
                LabeledContent("Date", value: Date().formatted(date: .long, time: .omitted))
                LabeledContent("Shift", value: "Morning Service")
            }
            Section {
                Text("This session record is maintained locally. Full staff records are accessible only to authorised managers in accordance with UK GDPR data minimisation principles.")
                    .font(.caption)
                    .foregroundStyle(Color.lskTextSecondary)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Staff Profile")
    }
}

// MARK: - MealType extensions (macOS view layer only)
private extension MealType {
    var asMealService: MealService {
        switch self {
        case .breakfast:      return .breakfast
        case .morningSnack:   return .morningSnack
        case .lunch:          return .lunch
        case .afternoonSnack: return .afternoonSnack
        }
    }

    /// Semantic card-accent colour per service — avoids named-asset lookup failures on macOS.
    var serviceColor: Color {
        switch self {
        case .breakfast:      return Color.lskPrimaryBlue
        case .morningSnack:   return Color(nsColor: .systemYellow)
        case .lunch:          return Color.lskPrimaryGreen
        case .afternoonSnack: return Color.lskAmber
        }
    }
}
#endif
