# Part B — KitchenVision (visionOS)

**The visionOS spatial app (`KitchenVision` target) is implemented inside the same Xcode project as Part A.**

To run the visionOS app:
1. Open `PartA-iPadOS-macOS/LittleStarsKitchenApp.xcodeproj`
2. Select the **KitchenVision** scheme from the scheme picker
3. Choose the **Apple Vision Pro** simulator (or a physical device) as the destination
4. Press Run (⌘R)

The `KitchenVision/` source folder inside `PartA-iPadOS-macOS/` contains all visionOS-specific code. The macOS and visionOS targets share mock data and models via the `KitchenSharedMockData` source group — this single-project, multi-target setup avoids duplicating business logic.

---

## App concept

**KitchenVision** is an immersive Kitchen Briefing Room for Catering Staff at Little Stars Nursery. Instead of checking a laptop or tablet before the morning service, a member of kitchen staff puts on Apple Vision Pro and is greeted with a spatial briefing environment: key service stats float in front of them, 3D dish cards fill their physical prep counter space, and nutritional compliance data appears as a dedicated floating window. The goal is to make the pre-service check feel immediate and spatial rather than screen-bound.

---

## The three scenes

### Scene 1 — KitchenDashboardView (Morning Briefing Glass Panel)

The main window that opens on launch. It uses `glassBackgroundEffect()` to appear as a frosted glass panel floating in the room. It shows:
- The date and the first meal service of the day
- Three stat chips: dishes ready / total, allergen alert count, and yesterday's compliance percentage — all driven by `PrepSessionManager`
- An ornament at the bottom of the panel with two action buttons: **Start Prep Briefing** (opens the immersive space) and **View Nutrition** (opens the nutrition window)

### Scene 2 — MealPrepImmersiveView (3D Dish Cards in Two-Depth Layout)

An `ImmersiveSpace` (mixed immersion style) built entirely in **RealityKit**. Dish cards appear as 3D box entities arranged in two rows at different depths — a closer row and a further row — so they feel like objects sitting on the prep counter at natural arm's reach. Each box:
- Is sized proportionally to the dish's ingredient count
- Has a colour that shows its preparation status: grey (not started), orange (in progress), green (completed)
- Carries a label rendered via `ImageRenderer` and applied as a `TextureResource` on a child plane entity
- Responds to `SpatialTapGesture` — tapping a card cycles its status through not started → in progress → completed

No SwiftUI attachment pipeline is used (it caused crashes in the Reality Launcher environment). Labels are applied asynchronously using `ImageRenderer` + `UnlitMaterial`.

### Scene 3 — NutritionSpatialView (Floating Compliance Window)

A `WindowGroup(id: "nutrition")` with `glassBackgroundEffect()`. It shows:
- A day-picker (segmented control for the last 7 days) and a service filter
- A horizontal **Swift Charts** bar chart: calories served per meal service for the selected day
- Compliance summary pills: oily fish days this week, fresh produce days this week
- A scrollable list of log entries for the selected day, with pass/fail indicators
- An amber warning banner if oily fish has been served fewer than twice this week (FSA requirement)

---

## Key visionOS APIs used

| API | Where used |
|-----|-----------|
| `glassBackgroundEffect()` | Scene 1 (KitchenDashboardView) and Scene 3 (NutritionSpatialView) |
| `ImmersiveSpace` + `openImmersiveSpace` / `dismissImmersiveSpace` | Scene 2 entry and exit from Scene 1 |
| `RealityView` with `build:` and `update:` closures | Scene 2 (MealPrepImmersiveView) |
| `ModelEntity`, `SimpleMaterial`, `UnlitMaterial` | 3D dish boxes and label planes in Scene 2 |
| `InputTargetComponent`, `CollisionComponent` | Makes dish entities hittable for tap gestures |
| `SpatialTapGesture().targetedToAnyEntity()` | Tap-to-advance prep status in Scene 2 |
| `ImageRenderer` → `TextureResource` | Rasterises dish name labels to GPU textures |
| `.ornament(attachmentAnchor:)` | Action buttons below the Scene 1 glass panel |
| `Swift Charts` (`Charts` framework) | Calories bar chart in Scene 3 |
| `@Observable` | `PrepSessionManager` state across scenes |

---

## PrepSessionManager and why it exists

`PrepSessionManager` is an `@Observable` class injected into all three scenes via `.environment()`. It holds a single `[String: PreparationStatus]` dictionary keyed by dish name. Any scene that reads `dishStatuses` becomes a SwiftUI dependency — when `advance(for:)` is called from a tap in the immersive space, SwiftUI automatically calls the `update:` closure on `RealityView`, refreshing box colours without any manual signalling.

The manager also persists dish statuses to `UserDefaults` so prep progress survives the app being backgrounded during a busy service. On first launch it seeds from `KitchenSharedMockData`.

The key design decision was to keep it `@Observable` rather than `ObservableObject` — this avoids the `@Published` boilerplate and works cleanly with the `@MainActor` isolation required by RealityKit's content closures.

---

## Testing

The visionOS test target is `KitchenVisionTests`. It runs hostless (no app host needed) and all test methods are `@MainActor` to match the `PrepSessionManager` and `RealityView` isolation context. Tests cover:
- `PrepSessionManager` status cycling (not started → in progress → completed → not started)
- `KitchenSharedMockData` non-empty assertions (dishes ≥ 8, nutritional logs ≥ 28)
- `PreparationStatus` `Codable` round-trip for UserDefaults persistence

To run: select the **KitchenVision** scheme → Product → Test (⌘U).
