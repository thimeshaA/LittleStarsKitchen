// ContentView.swift
// LittleStars Kitchen – Root navigation: TabView on iOS, NavigationSplitView on macOS.

import SwiftUI

struct ContentView: View {
    #if os(iOS)
    @State private var selectedTab: Int = 0
    #endif

    var body: some View {
        #if os(macOS)
        MacContentView()
        #else
        TabView(selection: $selectedTab) {

            DashboardView(selectedTab: $selectedTab)
                .tabItem { Label("Kitchen", systemImage: "house.fill") }
                .tag(0)

            WeeklyMealPlanView()
                .tabItem { Label("Meal Plan", systemImage: "calendar") }
                .tag(1)

            PrepLogListView()
                .tabItem { Label("Prep Log", systemImage: "pencil.and.list.clipboard") }
                .tag(2)

            AllergenReportView()
                .tabItem { Label("Allergens", systemImage: "exclamationmark.triangle.fill") }
                .tag(3)
        }
        .tint(Color.lskAccentOrange)
        #endif
    }
}
