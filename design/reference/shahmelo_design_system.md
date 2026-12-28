---
name: "Shahmelo Design System"
description: "Monochromatic, minimal, offline-first Android music player design system with balanced Light and Dark themes."
---

## Overview

Shahmelo is an offline-first local music player for Android smartphones. Its visual identity combines **Balanced Premium + Minimal Modern + Monochrome** principles: content-first hierarchy, crisp DM Sans typography, disciplined 8-point spacing, and a strictly monochromatic grayscale interface that lets local album artwork stand out naturally.

The brand personality is minimal, premium, elegant, calm, modern, and reliable. The Shahmelo mark pairs a minimal 4-bar audio waveform emblem with a clean geometric wordmark—rendered in pure black (`#0C0C0C`) on light surfaces and pure white (`#FCFCFC`) on dark surfaces, never with gradients.

## Colors

Shahmelo uses a strictly monochromatic grayscale palette (`Mono 0` through `Mono 1000`). Both Light and Dark themes are crafted independently with equal precision—Light mode uses warm-neutral canvas contrast (`#F7F7F7` canvas with `#FFFFFF` elevated surfaces), while Dark mode uses deep charcoal surfaces (`#0C0C0C` canvas, `#181818` surface, `#242424` elevated) rather than pure `#000000` halation.

Album artwork discovered from the user's device retains its original colors; all application chrome, controls, icons, navigation, and typography remain strictly monochromatic.

```yaml
colors:
  mono-0: "#FFFFFF"
  mono-25: "#FCFCFC"
  mono-50: "#F7F7F7"
  mono-100: "#EEEEEE"
  mono-150: "#E5E5E5"
  mono-200: "#DADADA"
  mono-300: "#BDBDBD"
  mono-400: "#A0A0A0"
  mono-500: "#858585"
  mono-600: "#686868"
  mono-700: "#4A4A4A"
  mono-800: "#303030"
  mono-850: "#242424"
  mono-900: "#181818"
  mono-950: "#0C0C0C"
  mono-1000: "#000000"
  light:
    background: "#F7F7F7"
    on-background: "#0C0C0C"
    surface: "#FFFFFF"
    on-surface: "#0C0C0C"
    surface-elevated: "#FFFFFF"
    surface-subtle: "#EEEEEE"
    surface-secondary: "#F0F0F0"
    primary: "#0C0C0C"
    on-primary: "#FFFFFF"
    secondary: "#EEEEEE"
    on-secondary: "#0C0C0C"
    text-primary: "#0C0C0C"
    text-secondary: "#686868"
    text-tertiary: "#858585"
    inverse-text: "#FFFFFF"
    icon-primary: "#181818"
    icon-secondary: "#686868"
    border-subtle: "#E5E5E5"
    border-strong: "#BDBDBD"
    progress-active: "#0C0C0C"
    progress-track: "#DADADA"
    nav-selected: "#0C0C0C"
    nav-unselected: "#858585"
  dark:
    background: "#0C0C0C"
    on-background: "#FCFCFC"
    surface: "#181818"
    on-surface: "#FCFCFC"
    surface-elevated: "#242424"
    surface-subtle: "#303030"
    primary: "#FFFFFF"
    on-primary: "#0C0C0C"
    secondary: "#242424"
    on-secondary: "#FCFCFC"
    text-primary: "#FCFCFC"
    text-secondary: "#BDBDBD"
    text-tertiary: "#858585"
    inverse-text: "#0C0C0C"
    icon-primary: "#FCFCFC"
    icon-secondary: "#BDBDBD"
    border-subtle: "#303030"
    border-strong: "#4A4A4A"
    progress-active: "#FFFFFF"
    progress-track: "#4A4A4A"
    nav-selected: "#FFFFFF"
    nav-unselected: "#858585"
```

## Typography

**DM Sans** is the sole typeface across the entire application, chosen for its clean geometric proportions, open counters, and legibility at compact mobile sizes. Timestamps and track durations use `tabular-nums` so numbers align cleanly in lists and scrubbers.

```yaml
typography:
  display-lg:
    fontFamily: "DM Sans"
    fontSize: 30px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "DM Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.3px
  title-lg:
    fontFamily: "DM Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "DM Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
  body-md:
    fontFamily: "DM Sans"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
  body-reg:
    fontFamily: "DM Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
  label-md:
    fontFamily: "DM Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
  caption-reg:
    fontFamily: "DM Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 14px
```

## Layout & Spacing

Shahmelo is designed Android-first for a primary `393 × 852 px` viewport, with fluid responsive layouts adaptable to `360 × 800 px` and `412 × 915 px`. Horizontal page padding is `16px` (`space-16`) or `20px` (`space-20`), with an Android status bar (`28px`–`32px` safe top inset) and system gesture navigation bar (`20px`–`24px` bottom inset). Touch targets are a minimum of `44px × 44px` (`48px` for primary controls).

```yaml
spacing:
  space-4: 4px
  space-8: 8px
  space-12: 12px
  space-16: 16px
  space-20: 20px
  space-24: 24px
  space-32: 32px
  space-40: 40px
  space-48: 48px
  space-64: 64px
```

## Elevation & Depth

Hierarchy relies on tonal surface separation (`background` → `surface` → `surface-elevated` → `surface-subtle`) and crisp `1px` `border-subtle` dividers rather than heavy drop shadows. Elevated overlays such as the persistent Mini Player and bottom sheets use a `1px` `border-subtle` edge and minimal ambient shadow only when floating over scrolling content. Glassmorphism and heavy backdrop blurs are strictly avoided.

## Shapes

Shahmelo uses a simplified, restrained corner radius scale for all ordinary non-player UI components:

- **Song artwork, small controls, input fields**: `8px` (`rounded-sm`)
- **Standard cards & grouped lists**: `12px` (`rounded-md`)
- **Large surfaces & bottom sheets**: `16px` (`rounded`)
- **Pills and chips**: Fully rounded (`rounded-full`)

Larger radii (`20px`, `24px`, `28px`) are reserved exclusively for the protected Now Playing player.

```yaml
rounded:
  sm: 8px
  md: 12px
  DEFAULT: 16px
  lg: 20px
  xl: 24px
  2xl: 28px
  full: 9999px
```

## Shared Track Row Specification

All ordinary song lists (Library, Album Detail, Artist Detail, Playlist Detail, Favorites, Search Results, Queue / Up Next, Create Playlist) share one canonical Track Row component:

- **Artwork**: `40 × 40px` (`w-space-40 h-space-40`), `8px` radius (`rounded-sm`)
- **Track title**: `14px` Medium/SemiBold (`font-body text-body-md`), single-line truncated
- **Artist name**: `12px` Regular (`font-label text-label-md`), secondary text color
- **Duration**: `12px` tabular numbers (`font-caption text-caption-reg tabular-nums`), `03:20` format
- **Spacing**: `2–4px` vertical text spacing, `12px` horizontal gap (`gap-space-12`), `8px` vertical row padding (`py-space-8`), `56px` minimum row height (`min-h-[56px]`)
- **Divider**: Standalone `1px` horizontal line (`#E5E5E5` Light / `#303030` Dark) between rows
- **Optional controls** (use only what the screen requires): Reorder Handle (`drag_handle`), Remove Button (`close`), Selection Checkbox, More Options (`more_vert`), Playing Indicator (equalizer overlay + subtle tonal row highlight)

## Motion & Micro-interaction

Animations are subtle, crisp, and purposeful. State changes (play/pause toggle, favorite heart, chip selection) respond within `120ms` using `ease-out`. Sheet transitions (Now Playing expansion, Queue bottom sheet) decelerate smoothly over `240ms`. No decorative looping animations or layout-thrashing transitions.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

Copy is calm, direct, and grounded in local device storage. Use sentence case for labels and actions (`Scan music`, `Play all`, `Add songs`), concise metadata (`12 tracks · 44 min`), and `tabular-nums` for all durations (`03:20`). Never reference online streaming, cloud sync, accounts, trending charts, or recommendations.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **List** → `@components/list.html` — `list-single`, `list-two-line`, `list-leading-icon`, `list-trailing-action`, `list-interactive`, `list-interactive-2`
- **States &amp; Feedback** → `@components/states.html` — `playback-error-snackbar`, `playback-error-sheet`, `selection-checkbox`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`

## Flutter Implementation Handoff Specifications

- **Protected Components (Locked)**: `08-now-playing-light`, `08-now-playing-dark`, and the persistent `Mini Player` bar are final and must be implemented with their exact layout, dimensions, controls, typography, and surface treatment.
- **Borderless Surface Hierarchy**: Do not draw card, input, button, or checkbox borders. Separate UI regions using tonal surface steps (`background` → `surface` → `surface-subtle`/`surface-elevated`) and standalone `1px` `border-subtle` dividers between list rows and above the bottom navigation bar.
- **Selection Checkboxes (`20 × 20px`, `6px` radius)**:
  - Light: Selected = `#0C0C0C` fill + `#FFFFFF` checkmark; Unselected = `#EEEEEE` fill.
  - Dark: Selected = `#FFFFFF` fill + `#0C0C0C` checkmark; Unselected = `#303030` fill.
- **System &amp; Edge States**:
  - **Empty Queue** (`09-queue-*`), **Search No Results** (`14-search-*`), **Empty Library** (`18-empty-library-*`), and **Empty Folder** (`22-folder-detail-*`) provide direct recovery CTAs.
  - **Permission Flows**: Rationale (`19-music-permission-*`) → Denied (`23-permission-denied-*`) → Permanently Denied (`24-permission-permanently-denied-*` with App Settings instructions).
  - **Scan Flows**: Scanning (`20-scanning-music-*`) → Scan Failed (`25-scan-failed-*` with Retry Scan and Check Permissions).
  - **Playback Error / Unavailable File**: Use the monochrome snackbar (`Unable to play track` + `Skip`) or bottom sheet (`Track unavailable` + `Remove from queue` / `Rescan library`) in `@components/states.html`.

## Do's and Don'ts

- **Do** keep every UI surface, icon, control, border, and text element strictly monochromatic (`Mono 0`–`Mono 1000`).
- **Do** preserve natural, rich colors inside local album artwork images.
- **Do** give Light and Dark themes equal craft and surface contrast.
- **Don't** use purple, blue, green, neon, or any colorful UI accents, gradients, or badges.
- **Don't** use excessive glassmorphism, backdrop-blur, oversized decorative cards, or iOS-style navigation chrome.
- **Don't** include internet, account, login, cloud sync, or streaming features.
