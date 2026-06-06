# AI Usage Documentation

This folder contains the full AI usage log for both code generation and UI mockup generation across Part A and Part B of this assignment.

**Student:** Thimesha Ansar | **ID:** IT22893734

## Files

- `AI_CODE_GENERATION_LOG.md` — every prompt sent to an AI tool for code assistance, the response or key snippet received, and what was done with it (used as-is, modified, or rejected, and why).
- `AI_UI_MOCKUP_LOG.md` — the prompts and tool used to generate the three UI mockup variations in `UI-Mockups/`.

## Tools used

| Purpose | Tool |
|---------|------|
| Code generation and debugging | Claude Code (VS Code extension) |
| UI mockup generation | Claude Artifacts (claude.ai) |

## Key areas where AI assistance was used

### Part A — macOS (LittleStarsKitchenApp)

- **Initial scaffold:** generating the base MVVM structure for the macOS app, including `NavigationSplitView` sidebar setup and `@Observable` ViewModel pattern.
- **macOS layout:** adapting the Assignment 1 iOS layouts to macOS conventions — replacing `TabView` with `NavigationSplitView`, adding `CommandMenu`, and building the `HSplitView` in `NutritionalLogView`.
- **Swift Charts integration:** constructing the three chart data series (`CaloriePoint`, `CompliancePoint`, `NutrientPoint`) from SwiftData `@Query` results, with FSA reference lines and RAG colour coding.
- **SwiftData model:** generating the `NutritionalLog` `@Model` struct with computed `meetsEYFSGuidelines` property and the `weeklyComplianceRate` calculation in `NutritionalLogViewModel`.
- **Dark mode colour tokens:** identifying the `NSColor` semantic token replacements for hardcoded RGB values that failed in dark mode.

### Part B — visionOS (KitchenVision)

- **visionOS target setup:** generating the initial `App` entry point with `WindowGroup` + `ImmersiveSpace` declarations and `openImmersiveSpace` / `dismissImmersiveSpace` call patterns.
- **RealityView entity construction:** generating `ModelEntity` box entities with `SimpleMaterial` and `UnlitMaterial`, `InputTargetComponent`, and `CollisionComponent` for tap interaction.
- **ImmersiveSpace debugging:** resolving `RealityView` attachment crashes in the Reality Launcher by switching from the SwiftUI attachment pipeline to `ImageRenderer` + `TextureResource` for dish name labels. AI identified the pattern; bisection confirmed the root cause.
- **PrepSessionManager:** generating the `@Observable` state manager with `UserDefaults` persistence for dish status across headset removal/reattach.

### What AI could not do

- Resolve the `@MainActor Task` deadlock that silently disabled the immersive space button after first tap — required manual runtime investigation.
- Identify removed visionOS 26.2 APIs (`DirectionalLightComponent`, `PointLightComponent`, `HoverEffectComponent`) — AI suggestions used WWDC23-era APIs that no longer exist. Required manual correction against the current SDK headers.
- Debug Reality Launcher silent crashes — these produce no stack trace. Required systematic bisection (removing one API call at a time) rather than reading any error output.

## AI usage policy compliance

All code produced with AI assistance was reviewed, modified where necessary, and can be explained line-by-line in the viva. Prompts and responses are logged in the files above. No prompt-generated code was committed without being read and understood.
