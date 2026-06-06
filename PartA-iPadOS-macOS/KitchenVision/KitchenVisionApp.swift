// KitchenVisionApp.swift
// KitchenVision – visionOS 26.2 "The Immersive Kitchen Briefing Room"

import SwiftUI

@main
struct KitchenVisionApp: App {

    @State private var prepSession = PrepSessionManager()
    @State private var immersionStyle: ImmersionStyle = .mixed

    var body: some Scene {

        // Scene 1: Morning briefing glass panel
        WindowGroup {
            KitchenDashboardView()
                .environment(prepSession)
        }
        .defaultSize(width: 520, height: 480)

        // Scene 2: Immersive meal prep spatial experience
        ImmersiveSpace(id: "MealPrepSpace") {
            MealPrepImmersiveView()
                .environment(prepSession)
        }
        .immersionStyle(selection: $immersionStyle, in: .mixed)

        // Scene 3: Nutritional compliance spatial window
        WindowGroup(id: "nutrition") {
            NutritionSpatialView()
                .environment(prepSession)
        }
        .defaultSize(width: 640, height: 520)
    }
}
