# BabiApp Bento Redesign Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Redesign BabiApp into a breathtaking, playful minimalist "Bento Grid" theme in warm Light Mode (Cream/Marshmallow tones) and add "Sweet Side" features (Love Sticky Notes, Daily Mood Check-in, and Bento Milestones).

**Architecture:** Maintain our clean decoupled architecture (`data/`, `domain/`, `presentation/`), updating `AppState` to manage and persist love sticky notes and partner moods, and completely rebuilding `theme.dart` and the presentation widgets to enforce a bento box layout.

**Tech Stack:** Flutter 3.x, Custom Bento Grid Layouts, Pastel Marshmallow Color System, Playful Spring Animations.

---

## User Review Required

> [!IMPORTANT]
> **Light Mode Primary Pivot**: We are switching from a dark twilight theme to a warm, playful marshmallow cream light mode (`Color(0xFFFFF9F5)`) with soft pastel accents (pink, peach, lavender). Dark mode is suspended for this iteration to gather your feedback on this gorgeous light theme first!

> [!TIP]
> **Bento Grid Layout**: Feed posts, chat bubbles, and settings will all be enclosed inside beautiful, distinct cards with thick rounded corners (`BorderRadius.circular(24)`), clean warm borders, and soft shadows to create a tactile "bento box" appearance.

## Open Questions

> [!IMPORTANT]
> **Mood Options**: We have predefined five cute couple moods: *Missing You 🥺*, *Loving 🥰*, *Sleepy 😴*, *Happy ☀️*, and *Busy 💼*. Do you have any custom moods or pet names you'd like us to include? (If not, these preset emojis will work beautifully!).

---

## Proposed Changes

We will update all core files inside [BabiApp](file:///c:/Users/Dell/Documents/BabiApp).

### 1. Re-Theming & Design System

Reconfigure all visual tokens for the Playful Minimalist Light Mode Bento System.

#### [MODIFY] [theme.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/core/theme.dart)
Define the warm marshmallow white background, soft pastels (pink, lavender, peach), chocolate-dark typography, thick playful borders, and bento card decorators.

---

### 2. State & Data Layer Expansion

Add models and controller functions for Love Sticky Notes and Daily Mood Check-ins.

#### [MODIFY] [models.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/data/models.dart)
Add `Mood` and `StickyNote` structural representations.

#### [MODIFY] [app_state.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/data/app_state.dart)
Extend `AppState` to initialize and manage daily mood checks, sticky notes lists, and custom profiles under the new light theme, while keeping our August 23, 2025 anniversary calculation active.

---

### 3. Bento Dashboard / Status Tab (Tab 3)

Rebuild the "Us" Tab into the ultimate Bento Box dashboard.

#### [MODIFY] [status_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/status_tab.dart)
A stunning grid of bento cards:
- **Anniversary Ticker Card**: Glowing pastel pink bento block with real-time ticking relationship counter.
- **Mood Board Card**: A playful, interactive tap check-in that synchronizes each partner's current mood.
- **Sticky Love Note Card**: An interactive post-it note that lets you edit and pin a sweet message for your partner.
- **Monthsary Countdown Card**: A lavender bento showing days left to the next 23rd.
- **App Settings Bento Card**: Quick-access modal sheet button for profiles and passwords.

---

### 4. Playful News Feed Tab (Tab 1)

Convert feed items into elegant, distinct bento card structures.

#### [MODIFY] [feed_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/feed_tab.dart)
Update text card padding, soft border curves, preset selectors, and comment blocks to match the new marshmallow light mode.

---

### 5. Playful Media Gallery Tab (Tab 2)

Group media files inside clean, rounded photo containers.

#### [MODIFY] [gallery_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/gallery_tab.dart)
Enrich the grid system to utilize soft borders and warm light-mode fullscreen viewers.

---

### 6. Marshmallow Chat Tab (Tab 3)

Rebuild the DM room with rounded bubble cards.

#### [MODIFY] [chat_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/chat_tab.dart)
Clean up bubble layouts, gradient cards, emoji sheets, and typing indicators to conform with the light minimalist theme.

---

### 7. App Entrypoint Update

Mount the updated theme and shell configuration.

#### [MODIFY] [main.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/main.dart)
Bind the new theme and verify full swipe-gestures PageView navigation.

---

## Action Items

### Task 1: Reconfigure Playful Bento Theme & Models
**Files:**
- Modify: [theme.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/core/theme.dart)
- Modify: [models.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/data/models.dart)
- Test: Structural compile checks

**Step 1: Write bento theme tokens**
Redefine `theme.dart` colors, card styles, and bento margins.
**Step 2: Update models**
Add mood and sticky note fields to `models.dart`.
**Step 3: Commit**
`git commit -m "feat: configure playful bento theme and models"`

---

### Task 2: Implement Mood and Sticky Note State
**Files:**
- Modify: [app_state.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/data/app_state.dart)
- Test: State update unit verification

**Step 1: Integrate mood check-in state**
Add active mood variables, setters, and mock seed values.
**Step 2: Integrate sticky notes state**
Add sticky note editing logic and reactive broadcasts.
**Step 3: Commit**
`git commit -m "feat: implement mood and sticky note state logic"`

---

### Task 3: Build Re-imagined Bento Dashboard (Tab 3)
**Files:**
- Modify: [status_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/status_tab.dart)
- Test: Layout render validation

**Step 1: Code Bento Ticker card**
Implement relationship ticker with bold, warm-pastel cards.
**Step 2: Code Interactive Mood Check-in bento**
Build tap-select emoji dashboard.
**Step 3: Code Love Sticky Note bento**
Build edit-form post-it cards.
**Step 4: Commit**
`git commit -m "feat: build re-imagined bento status dashboard"`

---

### Task 4: Re-theme News Feed Tab
**Files:**
- Modify: [feed_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/feed_tab.dart)
- Test: Post rendering checks

**Step 1: Re-skin post boxes**
Update text, comment headers, and cards to conform to bento guidelines.
**Step 2: Commit**
`git commit -m "feat: re-theme news feed tab to light bento"`

---

### Task 5: Re-theme Gallery, Chat, and Entrypoint
**Files:**
- Modify: [gallery_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/gallery_tab.dart)
- Modify: [chat_tab.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/presentation/chat_tab.dart)
- Modify: [main.dart](file:///c:/Users/Dell/Documents/BabiApp/lib/main.dart)
- Test: Global execution check

**Step 1: Apply light bento filters**
Update photo grid tiles, DM message bubble borders, and main.dart shell structure.
**Step 2: Commit**
`git commit -m "feat: complete bento re-theming across gallery, chat, and main"`

---

## Verification Plan

### Automated / Local Development Steps
1. Run the full project inside [BabiApp](file:///c:/Users/Dell/Documents/BabiApp):
   ```bash
   C:\src\flutter\bin\flutter.bat run -d chrome
   ```
2. The browser preview will display the gorgeous new warm-cream aesthetic.

### Manual UX Verification Checklist
- **Dashboard Bento**: Verify the relationship counter, monthsary, interactive sticky notes, and mood check-in grid render together as a tactile bento grid with distinct curves.
- **Mood Check**: Tap a mood emoji (e.g., 🥰) on the mood card. Swap profiles in settings and verify your partner instantly sees your updated active mood.
- **Sticky Note**: Edit the sticky note text, press save, and verify it updates the pin board instantly.
- **Feed/Gallery/Chat**: Confirm all tabs use the new high-contrast marshmallow light mode and scroll perfectly.
