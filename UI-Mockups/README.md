# UI Mockups — Part A (macOS)

**Student:** Thimesha Ansar | **ID:** IT22893734

This folder contains the three AI-generated mockup variations produced for the Part A macOS app (LittleStarsKitchenApp). Full evaluation of each variation is in the Report (Section 5 — UI design and the AI mockup process).

**AI tool used:** Claude Artifacts (claude.ai)
Selected because it generates interactive SwiftUI-style HTML mockups evaluable against macOS platform conventions in real time — sidebar layout, split views, and hover states can be assessed before writing any code.

The prompts used to generate each variation are logged in `AI-Usage/AI_UI_MOCKUP_LOG.md`.

---

## Mockup 1 — Form-centric layout (`mockup-variation-1.png`)

A single-column scrolling Form layout where every screen is centred in the window. Dashboard uses a VStack of stat tiles stacked vertically.

**Verdict: Rejected.** Does not use the available horizontal space on a Mac display. Ignores NavigationSplitView conventions. Would feel like an iPhone app stretched to fill a desktop window. No sidebar; navigation is modal rather than persistent.

---

## Mockup 2 — Split panel layout (`mockup-variation-2.png`)

A two-column layout: fixed sidebar on the left, content area on the right. Dashboard uses an HStack of stat tiles separated by Dividers. The Nutritional Log screen shows the entry form on the left and the log list on the right.

**Verdict: Partially adopted.** The HStack stat tile row was carried forward to the final design. The split panel pattern informed `NutritionalLogView`. The content area was redesigned to be more information-dense — card grids and status strips rather than a single-focus detail pane.

---

## Mockup 3 — Mission Control layout (`mockup-variation-3.png`)

Full-width dashboard with a sidebar, a service-status strip at the top of the detail area (one chip per meal service: Breakfast / Lunch / Snack), and a grid of compliance cards below. Each card has a coloured left border (green = compliant, amber = partial, red = non-compliant).

**Verdict: Selected as the basis for the final design.** The status strip gives Catering Staff an at-a-glance picture of the current service without requiring any navigation. The coloured card grid mirrors how kitchen staff already think about service periods. The layout makes compliance state immediately visible from across the kitchen — a genuinely macOS-appropriate information density.

---

## Final design synthesis

The final app combines Mockup 2 (HStack stats row, split panel in `NutritionalLogView`) with Mockup 3 (service status strip, coloured compliance card grid, RAG left border). Neither mockup was used in isolation — the final design took the strongest element from each and discarded the weaker elements.
