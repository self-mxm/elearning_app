---
name: "FormaFlow"
description: "Dark-first mobile e-learning design system pairing deep olive-charcoal surfaces with high-energy electric lime accents and crisp neo-grotesque typography."
---

## Overview

FormaFlow is a structured mobile e-learning design system built for focused study, clear progression tracking, and effortless content discovery. Inspired by modern dark-mode learning interfaces, it pairs deep olive-charcoal surfaces with high-visibility electric lime highlights so learners immediately spot active courses, next lessons, and primary actions without visual fatigue.

The visual language balances **High-Contrast Clarity** with **Tactile Pill Geometry**: generous rounded cards, pill-shaped filter chips, and a floating bottom navigation bar keep navigation effortless one-handed on mobile.

## Colors

The palette is anchored by an electric lime accent (`#DDF247`) derived from the reference visual direction, set against deep olive-charcoal dark surfaces (`#13140A` to `#35362A`) for comfortable extended reading and video playback.

- **Primary & Accent:** Electric lime (`accent` / `primary-container`) signals primary actions, active category filters, featured courses, and completion progress.
- **Surfaces:** Tonal olive-charcoal tiers (`surface`, `surface-container-low`, `surface-container`, `surface-container-high`) separate cards and sections without heavy borders.
- **Semantic Status:** Dedicated `warning` and `error` containers communicate scheduled course retirements and blocked states clearly without alarmism.

```yaml
colors:
  accent: "#DDF247"
  on-accent: "#1A1E00"
  warning: "#F59E0B"
  on-warning: "#1A1200"
  warning-container: "#3B2806"
  on-warning-container: "#FDE68A"
  success: "#4ADE80"
  on-success: "#052E16"
  light:
    primary: "#596400"
    on-primary: "#FFFFFF"
    primary-container: "#DDF247"
    on-primary-container: "#2D3400"
    secondary: "#5B6322"
    on-secondary: "#FFFFFF"
    secondary-container: "#DFE999"
    on-secondary-container: "#2D3400"
    tertiary: "#226773"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#B1F1FF"
    on-tertiary-container: "#00363E"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FBFAE8"
    on-background: "#1B1C12"
    surface: "#FBFAE8"
    surface-dim: "#DCDBC9"
    surface-bright: "#FBFAE8"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F5F4E2"
    surface-container: "#F0EFDD"
    surface-container-high: "#EAE9D7"
    surface-container-highest: "#E4E3D2"
    on-surface: "#1B1C12"
    surface-variant: "#E3E4C9"
    on-surface-variant: "#464835"
    outline: "#777962"
    outline-variant: "#C7C8AE"
    inverse-surface: "#303125"
    inverse-on-surface: "#F3F2E0"
    inverse-primary: "#BDD124"
  dark:
    primary: "#D9EE43"
    on-primary: "#1A1E00"
    primary-container: "#D9EE43"
    on-primary-container: "#1A1E00"
    secondary: "#C3CD80"
    on-secondary: "#2D3400"
    secondary-container: "#434B0B"
    on-secondary-container: "#EEF7A6"
    tertiary: "#91D1DE"
    on-tertiary: "#00363E"
    tertiary-container: "#004E5A"
    on-tertiary-container: "#D4F7FF"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#13140A"
    on-background: "#E4E3D2"
    surface: "#13140A"
    surface-dim: "#13140A"
    surface-bright: "#393A2E"
    surface-container-lowest: "#0E0F06"
    surface-container-low: "#1B1C12"
    surface-container: "#1F2015"
    surface-container-high: "#2A2B1F"
    surface-container-highest: "#35362A"
    on-surface: "#E4E3D2"
    surface-variant: "#464835"
    on-surface-variant: "#C7C8AE"
    outline: "#91927B"
    outline-variant: "#464835"
    inverse-surface: "#E4E3D2"
    inverse-on-surface: "#303125"
    inverse-primary: "#596400"
```

## Typography

**Instrument Sans** anchors headings and course titles with crisp neo-grotesque geometry, paired with **Alata** for clean, legible body copy and **Source Code Pro** for durations, lesson counters, and tabular progress metrics.

```yaml
typography:
  display-lg:
    fontFamily: "Instrument Sans"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Instrument Sans"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Instrument Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Instrument Sans"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.15px
  title-lg:
    fontFamily: "Instrument Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Alata"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Alata"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
```

## Layout & Spacing

Mobile-first `390px` layout built on a strict `4px` / `8px` spacing scale. Outer page gutters are `20px` (`page-margin`), card internal padding is `16px` (`gutter-md`), and vertical section rhythm uses `24px` (`gutter-lg`). A floating bottom navigation bar (`z-30`) sits `16px` above the bottom edge with `96px` bottom clearance on `<main>` so scrollable content never hides behind it.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  page-margin: 20px
  section: 28px
```

## Elevation & Depth

Depth is communicated strictly through **Tonal Layering** rather than drop shadows. The root canvas sits on `surface` (`#13140A`), primary cards step up to `surface-container` (`#1F2015`), interactive controls and nested rows sit on `surface-container-high` (`#2A2B1F`), and subtle `1px` `outline-variant` borders define inactive pills and secondary buttons.

## Shapes

Generous, friendly pill and soft-rectangle geometry defines the mobile experience: full pills (`9999px`) for primary CTAs, filter chips, and the floating bottom navigation bar; `20px` (`lg`) for course cards and hero banners; `12px` (`md`) for module rows and input fields.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp and responsive. Button presses and chip toggles respond within `120ms`, while progress bar fills and accordion module expansions ease out over `220ms` without layout-thrashing animations.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Language:** French throughout (`fr`), natural, direct, and encouraging without academic stiffness.
- **Tone:** Clear, supportive, and action-oriented ("Reprendre la leçon", "Marquer comme terminée", "Explorer le catalogue").
- **Capitalisation:** Sentence case on all headings, buttons, and filter chips.
- **Numbers & Progress:** Tabular numerals (`tabular-nums`) for lesson counts (`4 / 12 leçons`), durations (`6h 45min`), ratings (`4,8 ★`), and daily goal streaks (`3 / 5 leçons aujourd'hui`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
