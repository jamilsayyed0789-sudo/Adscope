---
name: "Adsscope Mobile SaaS"
description: "Modern dark-mode Android business communication automation design system with crisp indigo and teal accents."
---

## Overview

Adsscope is a modern, dark-mode Android SaaS application built for small businesses, retail shops, and service providers to automate SMS, WhatsApp Business, and call-event replies. The visual language is calm, trustworthy, and effortless for non-technical business owners: deep midnight-navy surfaces reduce eye strain, crisp white and muted slate typography keeps metrics scannable at a glance, and vibrant indigo (`#635BFF`) and emerald-teal (`#00C2A8`) accents guide primary actions without visual clutter.

## Colors

The palette is anchored to a deep midnight canvas (`#0B1020`) and elevated slate-navy cards (`#151D30`), paired with electric indigo for primary actions and emerald-teal for secondary automation highlights. Semantic status colors (`success`, `warning`, `error`) are reserved strictly for live automation states, delivery indicators, and permission alerts.

```yaml
colors:
  background: "#0B1020"
  on-background: "#FFFFFF"
  surface: "#151D30"
  on-surface: "#FFFFFF"
  surface-elevated: "#1C263F"
  on-surface-elevated: "#FFFFFF"
  surface-subtle: "#111829"
  on-surface-muted: "#9CA3AF"
  primary: "#635BFF"
  on-primary: "#FFFFFF"
  primary-container: "#1E1B4B"
  on-primary-container: "#E2DFFF"
  secondary: "#00C2A8"
  on-secondary: "#00201B"
  secondary-container: "#00382F"
  on-secondary-container: "#65FADE"
  success: "#22C55E"
  on-success: "#002109"
  success-container: "#052E16"
  on-success-container: "#6BFF8F"
  warning: "#F59E0B"
  on-warning: "#2A1700"
  warning-container: "#451A03"
  on-warning-container: "#FFDDB8"
  error: "#EF4444"
  on-error: "#410004"
  error-container: "#450A0A"
  on-error-container: "#FFDAD7"
  outline: "#2B354F"
  outline-variant: "#1E273D"
```

## Typography

Adsscope uses **Inter** across all display, headline, title, body, and label roles for maximum legibility on Android screens, paired with **JetBrains Mono** for OTP codes, character counters, phone numbers, and timestamps. Tabular numerals (`tabular-nums`) are applied to all metrics, quotas, and timestamps.

```yaml
typography:
  display-md:
    fontFamily: "Inter"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 38px
    letterSpacing: -0.5px
  display-md-mobile:
    fontFamily: "Inter"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-lg:
    fontFamily: "Inter"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.3px
  headline-md:
    fontFamily: "Inter"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Inter"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.3px
  mono-md:
    fontFamily: "JetBrains Mono"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
```

## Layout & Spacing

Designed exclusively for Android mobile viewports (`390px` base width) with generous touch targets (minimum `48px` height for primary buttons and list rows), `16px` horizontal page margins, and `12px`–`16px` vertical rhythm between cards. Bottom navigation bars reserve `80px` of bottom scroll clearance so content never hides behind navigation chrome.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 28px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy is achieved through **tonal layering** (`#0B1020` canvas → `#151D30` cards → `#1C263F` elevated sheets/inputs) reinforced by subtle `1px` `outline-variant` (`#1E273D`) hairline borders. Primary action buttons and active navigation indicators use a soft indigo tint without heavy drop shadows or neon glow blobs.

## Shapes

Cards and containers use smooth `16px` (`lg`) corners; interactive inputs and buttons use `12px` (`md`); status badges and toggles use `9999px` (`full`). Nested elements inside padded cards step down one radius level (`12px` or `8px`) to maintain concentric alignment.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are crisp and responsive, giving immediate tactile feedback on toggles, tab switches, and button presses without distracting decorative loops.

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
  surface-exit:
    duration: 160ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Clear, reassuring, and practical—written for busy shop owners and service providers, avoiding developer jargon.
- **Capitalisation:** Sentence case for headings, labels, and list items; concise verb-first labels for buttons (e.g., `Create Automation`, `Send Reset Link`, `Save Rule`).
- **Numbers & dates:** Tabular numerals for all counts, percentages, and Indian Rupee (`₹`) pricing. Relative timestamps (`2m ago`, `Today, 10:42 AM`) for activity logs.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Toggle** → `@components/toggle.html` — `toggle-standard`, `toggle-label`, `toggle-description`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
