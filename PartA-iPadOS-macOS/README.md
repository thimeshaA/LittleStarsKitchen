# Part A — LittleStarsKitchenApp (macOS)

**Student:** Thimesha Ansar | **ID:** IT22893734

## What the app does and who it is for

LittleStarsKitchenApp is a macOS catering management tool built for the **Catering Staff** role at Little Stars Nursery & Daycare. It helps staff plan the weekly menu, log meal preparation progress, track child allergen alerts, and record nutritional compliance data against FSA and EYFS guidelines — all in one native Mac interface. The app maps to the NurseryConnect case study and requires no login.

---

## What was carried forward from Assignment 1

The following screens and data models were built in Assignment 1 and extended into macOS for this submission:

| Screen | View file |
|--------|-----------|
| Dashboard | `Views/Dashboard/DashboardView.swift` → `Views/MacOS/MacContentView.swift` (MacDashboardView) |
| Weekly Meal Plan | `Views/MealPlan/WeeklyMealPlanView.swift` |
| Prep Log | `Views/PrepLogger/PrepLogListView.swift` |
| Allergen Report | `Views/AllergenReport/AllergenReportView.swift` |
| Staff Profile | `MacStaffProfileView` (inside MacContentView.swift) |

Core models carried forward: `MealPlan`, `DayPlan`, `MealSlot`, `Dish`, `PrepLog`, `DishSubstitution`, `AllergenSessionEntry`, and all supporting enumerations (`MealType`, `PrepStatus`, `AllergenSeverity`, `NutritionalTag`, `DayOfWeek`).

---

## What is new in Assignment 2

### Nutritional Compliance Logger
A brand-new feature not present in Assignment 1. Catering staff can log each meal service against FSA/EYFS nutritional criteria: calories served, oily fish, red meat, fresh fruit or veg, and dairy. The logger detects compliance shortfalls (for example, oily fish served fewer than twice this week) and shows colour-coded banners. Data is stored in SwiftData as `NutritionalLog` records.

- `Models/NutritionalLog.swift` — SwiftData model
- `ViewModels/NutritionalLogViewModel.swift` — `@Observable` ViewModel
- `Views/MacOS/NutritionalLogView.swift` — split-panel entry form + coloured log list

### Kitchen Analytics (Swift Charts)
A dedicated Analytics screen (`Views/MacOS/KitchenChartsView.swift`) renders three charts from live SwiftData records:

1. **Weekly Calorie Coverage** — stacked bar chart, per service per day, with an FSA 1400 kcal rule line
2. **EYFS Compliance Rate** — bar chart with red/amber/green zones
3. **Nutrient Coverage** — bubble/point chart showing which nutrient categories appeared each day

### Native macOS interface
The entire app uses a `NavigationSplitView` sidebar with seven sections. TabView is not used on macOS. Additional macOS-only features:
- **CommandMenu** ("Kitchen" menu) with keyboard shortcuts (⌘L, ⌘K, ⌘W, ⌘A)
- **Toolbar** with Log Meal, View Analytics, and Mark All Logged buttons
- **Multi-window**: a separate `WindowGroup(id: "nutritionLog")` opens the nutritional log form in its own detached window via `openWindow(id:)`
- **HSplitView** inside NutritionalLogView for side-by-side entry form and log list
- **Hover effects** on service cards (`.onHover`)

---

## How to run

1. Open `PartA-iPadOS-macOS/LittleStarsKitchenApp.xcodeproj` in Xcode.
2. Select the **LittleStarsKitchenApp** scheme and choose **My Mac** as the destination (macOS).
3. Press Run (⌘R). The app opens straight to the Kitchen Mission Control dashboard — no login required.
4. Mock data is seeded automatically on first launch.

---

## Advanced library used — Swift Charts

**Framework:** `Charts` (Swift Charts, introduced iOS 16 / macOS 13)

**How it is used:** `KitchenChartsView` imports `Charts` and renders three distinct chart types driven by real SwiftData `NutritionalLog` records from the last seven days. The integration goes beyond a token usage — each chart has custom axis labels, a legend, and meaningful colour coding (RAG compliance zones, FSA minimum reference line).

---

## Architecture

| Layer | Detail |
|-------|--------|
| Pattern | MVVM |
| State | `@Observable` ViewModels (`NutritionalLogViewModel`, `MealPlanViewModel`, `PrepLogViewModel`, `AllergenViewModel`) |
| Persistence | SwiftData (`@Model`, `ModelContainer`, `@Query`) — data survives app restarts |
| Platform split | `#if os(macOS)` guards isolate Mac-only views; shared models compile on both platforms |

---

## How to run tests

Two test targets cover the shared models and macOS-specific logic:

| Target | How to run |
|--------|-----------|
| `LittleStarsKitchenAppTests` | Select the **LittleStarsKitchenApp** scheme → Product → Test (⌘U). Runs NutritionalLogTests (UT-11 to UT-20) and the base model tests. |
| `KitchenMacTests` | Select the **KitchenMac** scheme → Product → Test (⌘U). Mirrors the iOS test suite, compiled against the macOS target. |

All tests use XCTest with in-memory `ModelConfiguration` so no on-disk database is touched.
