---
name: "Catppuccin TV"
description: "A dark-mode Material 3 TV launcher design system built on the Catppuccin Mocha pastel palette for living-room 10-foot legibility."
---

## Overview

Catppuccin TV pairs the soothing, low-glare dark surfaces of **Catppuccin Mocha** with **Material Design 3** tonal surface layering and generous rounded corners. Designed for 10-foot television viewing, it trades harsh pure-black backgrounds for deep slate-violet neutrals (`#11111b` Crust, `#181825` Mantle, `#1e1e2e` Base) and soft pastel accents (`#cba6f7` Mauve, `#89b4fa` Blue, `#a6e3a1` Green, `#fab387` Peach) that remain calm and legible in a dim living room.

## Colors

All colors come directly from the **Catppuccin Mocha** flavor (`catppuccin/flutter`), organized into Material Design surface tiers and semantic accent roles.

- **Surfaces:** `surface` (`#11111b` Crust) anchors the outer TV canvas, stepping up to `surface-container-low` (`#181825` Mantle) for the left utility column and top bar, `surface-container` (`#1e1e2e` Base) for the main app stage, `surface-container-high` (`#313244` Surface0) for app tiles and weather cards, and `surface-container-highest` (`#45475a` Surface1) for focused or hovered states.
- **Accents:** `primary` (`#cba6f7` Mauve) marks active navigation pills and focus rings, paired with `on-primary` (`#11111b` Crust) for high contrast. `secondary` (`#89b4fa` Blue), `tertiary` (`#a6e3a1` Green), `peach` (`#fab387`), `yellow` (`#f9e2af`), and `teal` (`#94e2d5`) color-code app categories and weather indicators.

```yaml
colors:
  primary: "#cba6f7"
  on-primary: "#11111b"
  primary-container: "#3f1e66"
  on-primary-container: "#eedbff"
  secondary: "#89b4fa"
  on-secondary: "#11111b"
  secondary-container: "#003062"
  on-secondary-container: "#d5e3ff"
  tertiary: "#a6e3a1"
  on-tertiary: "#11111b"
  tertiary-container: "#19511f"
  on-tertiary-container: "#c8ffc1"
  error: "#f38ba8"
  on-error: "#11111b"
  warning: "#f9e2af"
  on-warning: "#11111b"
  peach: "#fab387"
  teal: "#94e2d5"
  lavender: "#b4befe"
  pink: "#f5c2e7"
  surface: "#11111b"
  surface-container-low: "#181825"
  surface-container: "#1e1e2e"
  surface-container-high: "#313244"
  surface-container-highest: "#45475a"
  on-surface: "#cdd6f4"
  on-surface-variant: "#a6adc8"
  outline: "#585b70"
  outline-variant: "#45475a"
```

## Typography

**Jost** provides geometric clarity for the clock, category headers, and top bar labels at 10-foot viewing distance. **Ubuntu** handles app titles, weather metadata, and widget copy with open counters. **Source Code Pro** formats tabular time readouts and system status figures.

```yaml
typography:
  display-lg:
    fontFamily: "Jost"
    fontSize: 56px
    fontWeight: 600
    lineHeight: 64px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Jost"
    fontSize: 32px
    fontWeight: 600
    lineHeight: 38px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Jost"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Jost"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Ubuntu"
    fontSize: 16px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Ubuntu"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Jost"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0.15px
  label-sm:
    fontFamily: "Ubuntu"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.25px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

The TV launcher uses a **2-column asymmetric widescreen grid** with a fixed `280px` left utility column (clock, weather widget, and expandable widget slot) and a fluid right column divided into two rows: a compact Material top navigation bar and a scrollable categorized app grid. All spacing follows an `8px` base rhythm (`24px` outer viewport padding, `20px` column/row gutters, `16px` card padding).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 20px
  gutter-xl: 24px
  section: 32px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy relies on **Material Design 3 tonal surface stepping** rather than heavy drop shadows. Outer panels sit on `surface-container-low` (`#181825`) and `surface-container` (`#1e1e2e`), interactive app tiles and weather cards step up to `surface-container-high` (`#313244`), and D-pad / pointer focus rings use a crisp `2px` `primary` (`#cba6f7`) outline with subtle surface brightening to `surface-container-highest` (`#45475a`).

## Shapes

Generous Material Design corner radii soften the two-column TV shell: `28px` (`2xl`) for the primary left column, top bar, and main app container; `20px` (`xl`) for internal weather and widget cards; `16px` (`lg`) for app tiles; and `9999px` (`full`) for category pills and icon buttons.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  2xl: 28px
  full: 9999px
```

## Motion & Micro-interaction

Focus transitions and category pill switches respond within `150ms` using `cubic-bezier(0.2, 0, 0, 1)` so D-pad and pointer navigation feel immediate across the living-room screen. Focused app tiles scale subtly (`1.03`) without shifting neighboring grid tracks.

```yaml
motion:
  focus-shift:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  tab-switch:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

Copy is **concise, glanceable, and calm**. Category names use short Title Case nouns (`Streaming`, `Gaming`, `Music & Audio`, `Utilities`), weather readouts pair a numeric temperature with a two-word condition (`18°C · Partly Cloudy`), and empty widget slots use understated, helpful guidance (`Add-on Widget Slot`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
