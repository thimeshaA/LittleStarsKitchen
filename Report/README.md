# Report — SE4020 Assignment 02

**Student:** Thimesha Ansar
**Student ID:** IT22893734
**Part A Platform:** macOS
**Part B Option:** Option 2 — visionOS

---

## What this report covers

This single report covers both Part A (macOS) and Part B (visionOS).
It follows the structure required by the assignment brief exactly.
The watchOS section has been deleted as Option 2 was chosen.

---

## Part A — macOS App (LittleStarsKitchenApp)

### 1. Extension from Assignment 1

**Assignment 1 built:**
Catering Staff role for NurseryConnect (Little Stars Nursery & Daycare).
Two features: Weekly Meal Plan Viewer (read-only) and Meal Preparation
Logger (Create and Update). Architecture: MVVM with @Observable, SwiftData,
SwiftUI on iOS (iPhone).

**What is new in Part A:**
- Native macOS target with NavigationSplitView sidebar (7 sections)
- New NurseryConnect feature: Nutritional Compliance Logger — catering
  staff record whether each meal service met FSA/EYFS nutritional
  requirements. Includes new SwiftData model (NutritionalLog), new
  ViewModel (NutritionalLogViewModel), and new screen (NutritionalLogView)
  with coloured compliance card grid
- Swift Charts integration: KitchenChartsView with 3 charts
- macOS Toolbar with 3 actions and CommandMenu with 4 keyboard shortcuts
- Multi-window support for log detail

**Carried forward from Assignment 1:**
All 5 existing screens (Dashboard, Weekly Plan, Prep Logger, Allergen
Report, Meal Detail) and all 7 existing SwiftData models adapted for
macOS with platform guards and adaptive colour tokens.

---

### 2. The user and the need

Catering Staff at a nursery kitchen. The real need: staff must record
and verify nutritional compliance after every meal service to satisfy
EYFS Statutory Framework requirements and prepare evidence for Ofsted
inspections. Assignment 1 only showed a read-only compliance bar —
Assignment 2 adds the actual logging workflow that makes compliance
records auditable.

---

### 3. Advanced library integration

**Library:** Swift Charts (import Charts)

Used in KitchenChartsView with 3 charts driven by real SwiftData records:
- Weekly Calorie Coverage BarMark — coloured by meal service with FSA
  minimum reference line at 1400 calories/day
- EYFS Compliance Rate BarMark — bars coloured green/amber/red by
  compliance percentage, making kitchen performance instantly readable
- Nutrient Category Coverage PointMark — shows oily fish, red meat,
  fresh produce, dairy coverage per day

Genuine value: the red/amber/green compliance chart is the centrepiece
of the macOS app — a nursery manager can assess the kitchen's weekly
performance in under 2 seconds without reading any numbers.

---

### 4. Platform-specific feature

Four native macOS features used:

**NavigationSplitView** — replaces iOS TabView. Persistent sidebar with
7 sections and SF Symbol labels following Apple HIG.

**CommandMenu** — 4 keyboard shortcuts (⌘L Log Meal, ⌘K Analytics,
⌘W Weekly Plan, ⌘A Allergen Report) for keyboard-driven workflow during
a busy shift.

**Toolbar** — 3 ToolbarItems (Log Meal, View Analytics, Mark All Logged)
persistent across all sidebar sections.

**Multi-window** — WindowGroup for NutritionalLog detail opens in a
second macOS window via @Environment(\.openWindow), allowing staff to
reference a historical log while entering a new one.

---

### 5. UI design and the AI mockup process

See UI-Mockups/ folder for all 3 variations with screenshots.

**AI tool used:** Claude Artifacts (claude.ai)
Selected because it generates interactive SwiftUI-style HTML mockups
evaluable against macOS platform conventions in real time.

**Variation 1 — Form-centric layout:**
Single scrolling Form for all inputs. VStack stats on Dashboard.
Rejected — felt like a phone app on desktop, wasted horizontal space.

**Variation 2 — Split panel layout:**
Form on left, log list on right. HStack stats with Dividers on Dashboard.
Partially adopted — HStack stats and split panel informed the final layout.

**Variation 3 — Mission Control layout:**
Service status strip on Dashboard. Logs as coloured compliance cards with
left border (green/amber/red). Selected — best suited to catering staff
who need instant visual status without reading numbers.

**Final design:** Synthesised Variation 2 (HStack stats, split panel
structure) with Variation 3 (coloured card grid, service status strip).

---

### 6. Architecture and code quality

MVVM with @Observable macro throughout.
- Models (@Model): NutritionalLog plus all 7 carried-forward SwiftData models
- ViewModels (@Observable): NutritionalLogViewModel, MealPlanViewModel,
  PrepLogViewModel, AllergenViewModel
- Views: passive structs, no business logic
- Platform guards: #if os(macOS) in all shared files
- Colour tokens: 6 adaptive lsk tokens in SharedComponents.swift
  resolving to NSColor on macOS (dark mode safe) and RGB on iOS

Persistence: SwiftData with ModelContext, seeded from KitchenSharedMockData.

---

### 7. Testing and debugging

20 unit tests in LittleStarsKitchenTests using XCTest.
UT-01 to UT-10 cover Assignment 1 carry-forward behaviour.
UT-11 to UT-20 cover the new Nutritional Compliance Logger:
meetsEYFSGuidelines computed property, enum case counts, compliance
rate calculation, colour token non-nil assertion, mock data integrity.

Edge cases: division by zero in weeklyComplianceRate (returns 0.0 when
empty), weekend filtering (logs only on weekdays — nursery is closed
Saturday and Sunday), meetsEYFSGuidelines as computed not stored property
to prevent stale compliance state.

---

### 8. Regulatory and compliance awareness

**GDPR data minimisation:** Only child first names stored in
AllergenSessionEntry. Only staff first names in NutritionalLog.
No surnames, dates of birth, or other identifying data. All data
on-device in SwiftData — no network transmission.

**FSA 14 allergens:** AllergenReportView groups by severity, most
dangerous allergens visible first. The CommandMenu ⌘A shortcut ensures
fast access before any service.

**EYFS Statutory Framework:** The Nutritional Compliance Logger directly
supports the EYFS requirement that nurseries record children's nutritional
needs being met. meetsEYFSGuidelines checks calories > 0 and fresh
fruit/veg served — a real-time proxy for compliance.

**FSA oily fish guidance:** Amber warning banner triggers when oily fish
count falls below 2 by Wednesday, giving staff time to add a serving
before the Friday deadline.

**HACCP:** PrepLoggerView timestamps every dish preparation record,
supporting food safety audit trail requirements.

---

### 9. Challenges faced

**macOS dark mode colour failures:** Early hardcoded RGB colours appeared
white-on-white in dark mode. Fixed by replacing all colours with NSColor
semantic tokens in SharedComponents.swift.

**meetsEYFSGuidelines stored vs computed:** Initial implementation stored
the boolean in SwiftData. This created stale state when other fields were
updated. Fixed by making it a computed property that always reflects
current field values.

---

## Part B — Option 2 — visionOS (KitchenVision)

### Concept, target audience, and spatial computing use

**Concept:** The Immersive Kitchen Briefing Room.
Before each meal service, the head chef puts on Apple Vision Pro for
a 60-second spatial briefing instead of reading a screen. Three scenes
guide them: a glass briefing panel (what to prepare today), an immersive
space with 3D dish cards (the prep list), and a floating nutrition window
(compliance status).

**Target audience:** Catering Staff at Little Stars Nursery — specifically
the head chef running the pre-service check.

**Spatial computing justification:** The two-depth card layout communicates
priority spatially — front-row cards are urgent, back-row cards are
secondary. This is impossible to replicate on a flat screen. The chef
physically interacts with the prep list by tapping cards to mark progress,
mirroring the physical movement of a real kitchen briefing.

---

### Spatial interaction rationale

**Two-depth layout (z = -1.4m front, z = -2.4m back):** Uses depth
perception — uniquely spatial — to communicate priority. Not a
stylistic choice. The information hierarchy has spatial meaning.

**Tap to cycle status (not started → in progress → completed):**
Mirrors the physical action of crossing items off a list, but spatially.
The chef reaches out and taps a dish card the way they would mark a
physical prep sheet.

**Colour coding at a glance:** Grey/orange/green status is readable from
3 metres away without approaching the cards. A chef monitoring the kitchen
from a distance can assess overall prep progress instantly.

**PrepSessionManager persistence:** Progress survives closing and reopening
the ImmersiveSpace — essential for a busy kitchen where the chef may
remove the headset and return mid-service.

Goes beyond flat UI in 3D: depth encodes priority, physical reach encodes
action, spatial distribution encodes the kitchen prep counter. None of
this is possible on a flat screen.

---

### Learning reflection

**Resources studied:**

1. WWDC23 — "Meet RealityKit for spatial computing"
   Learned: RealityView content/update/attachments pattern, ModelEntity
   construction, SimpleMaterial, InputTargetComponent for interaction.

2. WWDC23 — "Develop your first immersive app"
   Learned: ImmersiveSpace lifecycle, .mixed vs .full immersion,
   how WindowGroup and ImmersiveSpace coexist, openImmersiveSpace patterns.

3. Apple Developer — "Hello World visionOS sample"
   Learned: @Environment(openWindow), ornament positioning,
   glassBackgroundEffect, RealityView update closure for reactive 3D.

**What was new:**
The separation between WindowGroup (2D) and ImmersiveSpace (3D) as
distinct rendering pipelines managed by separate OS processes. A crash
in the Reality Launcher produces no error dialog — the button that opened
the space stays disabled silently. This required a completely different
debugging methodology: systematic API removal (bisection) rather than
reading stack traces.

**What was hard:**
visionOS 26.2 removed several APIs still documented in WWDC sessions:
DirectionalLightComponent, PointLightComponent, HoverEffectComponent.
The SwiftUI attachment pipeline crashed the Reality Launcher silently
when @Observable environment objects were resolved inside attachment
child views. Each crash required bisection to identify.

The @MainActor Task deadlock was the most subtle issue: openImmersiveSpace
is itself @MainActor — annotating the Task closure explicitly caused a
silent deadlock where the button fired once then never again.

**Applied concept — the arc and depth formula:**
Front row: x = -1.2 + Float(index) / Float(max(total-1,1)) * 2.4
Back row: x = -0.9 + Float(index) / Float(max(total-1,1)) * 1.8
Front z = -1.4, back z = -2.4, both at y = 1.4 (standing eye level).
Negative z is forward in visionOS right-hand coordinates.
The staggered x offset means back cards are visible between front cards.

---

## AI usage summary

Full logs are in AI-Usage/.

**Code generation:** Claude Code (VS Code extension) used for initial
scaffold, macOS NavigationSplitView structure, SwiftData model creation,
Swift Charts integration, and visionOS target setup. All generated code
was reviewed and modified. Several AI suggestions used removed APIs
(DirectionalLightComponent, PointLightComponent in visionOS 26.2) and
required manual correction.

**UI mockups:** Claude Artifacts (claude.ai) used to generate 3 interactive
HTML mockup variations. Screenshots in UI-Mockups/. Evaluation and design
decision documented in Section 5 above.

**Key lesson:** AI tools generate code based on training data that may
predate the SDK version being targeted. For visionOS 26.2 beta, all
RealityKit suggestions required manual validation. The debugging process
— systematic bisection of the Reality Launcher crash — could not be
assisted by AI and required manual runtime investigation.
