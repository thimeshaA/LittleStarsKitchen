# SE4020 - Mobile Application Design and Development

## Assignment 02 - Submission Repository

**BSc (Hons) in Information Technology, Year 4 - Semester 1, 2026**

This is the submission repository for Assignment 02. Everything submitted for this assignment lives here: two codebases, the report, UI mockups, AI usage logs, and demo videos. Read this file fully before the viva.

---

## What this assignment contains

Assignment 02 has two parts and is worth **25%** of the module.

| Part | What it is | Marks |
|------|------------|-------|
| **Part A** (compulsory) | A macOS app built in SwiftUI, extending the Assignment 1 NurseryConnect work | 10 |
| **Part B** (Option 2) | A visionOS spatial app **(15 marks)** | up to 15 |

Two codebases (Part A and Part B Option 2) and one report covering both parts are committed here.

**Deadline:** 3rd June 2026
**Vivas:** 6th and 7th June 2026

---

## Student details

| Field | Value |
|-------|-------|
| **Name** | Thimesha Ansar |
| **Student ID** | IT22893734 |
| **Email** | IT22893734@my.sliit.lk |
| **Part A platform** | macOS |
| **Part B option** | Option 2 — visionOS |

---

## Repository structure

```
se4020-2026-Assignment02/
├── README.md                  <- this file
├── STUDENT_DETAILS.md         <- filled in
├── .gitignore                 <- Xcode/Swift ignore rules
│
├── PartA-iPadOS-macOS/        <- LittleStarsKitchenApp (macOS + visionOS targets)
│
├── PartB/
│   ├── Option1-watchOS/       <- not chosen — folder left with README intact
│   └── Option2-visionOS/      <- KitchenVision (visionOS) — chosen option
│
├── Report/                    <- single report covering Part A AND Part B
│
├── UI-Mockups/                <- 3 AI-generated mockup variations (macOS)
│
├── AI-Usage/                  <- AI prompt and response logs
│
└── Demo/                      <- demo videos (mp4 files committed)
```

---

## Submission checklist

- [x] `STUDENT_DETAILS.md` completed (Thimesha Ansar, IT22893734, macOS, Option 2 — visionOS)
- [x] **Part A** Xcode project committed and builds without errors on macOS
- [x] Part A integrates Swift Charts (`Charts` framework) — three chart types in `KitchenChartsView`
- [x] Part A uses macOS native features — NavigationSplitView, CommandMenu, Toolbar, multi-window
- [x] **Part B** Option 2 (visionOS — KitchenVision) committed inside `PartA-iPadOS-macOS/` as a second target
- [x] **At least 3** distinct AI-generated UI mockup variations added to `UI-Mockups/`
- [x] **Report** added to `Report/` covering both Part A and Part B
- [x] AI usage logs completed in `AI-Usage/` (code generation and UI mockup logs)
- [x] Demo videos committed to `Demo/` (`IT22893734-macOs.mp4`, `IT22893734-visionOS.mp4`)
- [ ] External demo video links pasted into `Demo/README.md` (if required by the submission portal)
- [x] All code is my own and I can explain every line in the viva

---

## How to run

### Part A — LittleStarsKitchenApp (macOS)

1. Open `PartA-iPadOS-macOS/LittleStarsKitchenApp.xcodeproj` in Xcode.
2. Select the **LittleStarsKitchenApp** scheme and choose **My Mac** as destination.
3. Press Run (⌘R). No login required — mock data seeds automatically.

### Part B — KitchenVision (visionOS)

1. Open the same `PartA-iPadOS-macOS/LittleStarsKitchenApp.xcodeproj`.
2. Select the **KitchenVision** scheme and choose the **Apple Vision Pro** simulator.
3. Press Run (⌘R). The glass briefing panel opens immediately.

---

## Important rules

- **No login or authentication.** Both apps launch straight into their main functionality.
- **Write your own code.** AI assistance is allowed, but all prompts and responses are attached in `AI-Usage/`. Every line can be explained in the viva.
- **This is an individual assignment.** No code, mockups, or design decisions were shared with other students.

If anything is unclear, raise it on the course forum before the deadline, not after.
