---
name: LifeStream Aswan
colors:
  surface: '#fcf9f8'
  surface-dim: '#dcd9d9'
  surface-bright: '#fcf9f8'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f2'
  surface-container: '#f0eded'
  surface-container-high: '#eae7e7'
  surface-container-highest: '#e5e2e1'
  on-surface: '#1b1c1c'
  on-surface-variant: '#5b403d'
  inverse-surface: '#303030'
  inverse-on-surface: '#f3f0ef'
  outline: '#8f6f6c'
  outline-variant: '#e4beba'
  surface-tint: '#ba1a20'
  primary: '#af101a'
  on-primary: '#ffffff'
  primary-container: '#d32f2f'
  on-primary-container: '#fff2f0'
  inverse-primary: '#ffb3ac'
  secondary: '#b51a1b'
  on-secondary: '#ffffff'
  secondary-container: '#d93630'
  on-secondary-container: '#fffbff'
  tertiary: '#11651d'
  on-tertiary: '#ffffff'
  tertiary-container: '#307f34'
  on-tertiary-container: '#d8ffd0'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdad6'
  primary-fixed-dim: '#ffb3ac'
  on-primary-fixed: '#410003'
  on-primary-fixed-variant: '#930010'
  secondary-fixed: '#ffdad6'
  secondary-fixed-dim: '#ffb4ab'
  on-secondary-fixed: '#410002'
  on-secondary-fixed-variant: '#93000b'
  tertiary-fixed: '#a3f69c'
  tertiary-fixed-dim: '#88d982'
  on-tertiary-fixed: '#002204'
  on-tertiary-fixed-variant: '#005312'
  background: '#fcf9f8'
  on-background: '#1b1c1c'
  surface-variant: '#e5e2e1'
typography:
  display-lg:
    fontFamily: Noto Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 48px
  headline-lg:
    fontFamily: Noto Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 38px
  headline-md:
    fontFamily: Noto Sans
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 32px
  title-lg:
    fontFamily: Noto Sans
    fontSize: 18px
    fontWeight: '700'
    lineHeight: 26px
  title-md:
    fontFamily: Noto Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Noto Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 26px
  body-md:
    fontFamily: Noto Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 22px
  label-lg:
    fontFamily: Noto Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Noto Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 18px
  label-sm:
    fontFamily: Noto Sans
    fontSize: 10px
    fontWeight: '400'
    lineHeight: 14px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system establishes a human-centered, emergency-responsive visual language for blood donation operations across Aswan Governorate. The visual personality communicates urgency without panic, medical rigor without clinical detachment, and strong community solidarity tailored to Upper Egypt's cultural context.

The aesthetic fuses modern **Material 3 (M3)** standards with regional Arabic ergonomics:
- **Tone:** Vital, dependable, swift, compassionate.
- **RTL-First Architecture:** Complete native right-to-left layout alignment, icon mirrors (e.g., navigation Chevrons, directional progress bars), and Arabic typographic hierarchy.
- **Visual Style:** Tonal layering paired with subtle ambient diffusion. Clean white surfaces float on an ultra-light cool background, utilizing rich crimson signals to prioritize critical donor calls and real-time hospital requests.

## Colors

The palette balances urgent medical utility with high contrast and emotional reassurance across daytime Upper Egyptian sunlight environments:

- **Primary (`#D32F2F`):** Core blood red, dedicated to primary actions, emergency indicators, vital badges, and key navigation highlights.
- **Primary Dark (`#B71C1C`):** Used for pressed/hover states, high-priority alert headers, and critical status markers.
- **Primary Container / Light (`#FFEBEE`):** Soft rose tint for urgent alert backgrounds, unselected filter states, and active blood-type chip fills.
- **Surface & Background:**
  - `Background`: `#F8F9FA` (soft off-white to reduce glare and battery consumption).
  - `Surface`: `#FFFFFF` (pure white for elevated cards, bottom sheets, and dialogs).
  - `Outline / Border`: `#E0E0E0` (subtle structural divider for cards and inactive inputs).
- **Typography & Neutrals:**
  - `Text Primary`: `#212121` (near-black, WCAG AAA compliant for Arabic readability).
  - `Text Secondary`: `#757575` (supporting metadata, secondary labels, and timestamps).
- **Functional Semantics:**
  - `Success`: `#2E7D32` with container `#E8F5E9` (donation completed, inventory stable, verified donor).
  - `Warning`: `#F9A825` (low stock, verification pending).
  - `Error / Critical`: `#C62828` (immediate emergency dispatch, rare blood group alert).

## Typography

The design system is architected around the Cairo typographic scale (aliased using system Arabic rendering fallbacks). Arabic script demands approximately 15–20% taller line heights than Latin text to accommodate ascenders, descenders, and diacritics without visual collision.

- **Display & Headline Levels (Bold - 700):** Reserved for impact metrics (e.g., blood units needed, emergency countdowns) and main section headers.
- **Title & Button Levels (SemiBold - 600):** Applied across interactive controls, navigation tabs, card titles, and chip text to maintain readability on compact mobile viewports.
- **Body & Captions (Regular - 400):** Generous line heights (`22px` on `14px` font) provide high legibility for donor medical guidelines, location addresses, and instruction steps.
- **Latin Blood Group Codes (A+, O-, etc.):** Rendered with bold tabular proportions to ensure instant recognizability in mixed-language strings.

## Layout & Spacing

A strict 8-point base grid governs layout density. Mobile layouts feature a 4-column fluid structure with `16px` (`1rem`) outer screen margins, preserving touch clearance while maximizing information density for critical workflows.

- **Breakpoints:**
  - Compact (Mobile: 0 - 599px): Single column, full-width cards, sticky bottom action bar.
  - Medium (Tablet: 600 - 839px): 8-column layout, two-column hospital grid.
- **RTL Alignment Logic:**
  - Start alignment corresponds to screen-right.
  - End alignment corresponds to screen-left.
  - Horizontal spacing between icons and Arabic text is strictly pegged to `space-sm` (`8px`).
  - Emergency card padding is standardized to `space-md` (`16px`).

## Elevation & Depth

This system avoids heavy drop shadows, employing Material 3 tonal elevation and soft ambient diffusion:

- **Level 0 (Flat):** Used for background canvas (`#F8F9FA`).
- **Level 1 (Default Cards & Surfaces):** Surface `#FFFFFF` with a 1px border of `#E0E0E0` and an ambient shadow: `box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04)`.
- **Level 2 (Hospital Emergency Cards & Active Sheets):** Surface `#FFFFFF` with subtle primary-tinted ambient depth: `box-shadow: 0 4px 16px rgba(211, 47, 47, 0.08)`.
- **Level 3 (Floating Action & Urgent Badges):** `box-shadow: 0 6px 20px rgba(0, 0, 0, 0.12)`.
- **Level 4 (Modals & Bottom Navigation Bar):** `box-shadow: 0 -2px 12px rgba(0, 0, 0, 0.06)`, grounding the bottom navigation bar without hard lines.

## Shapes

The geometric framework balances approachable softness with clinical efficiency:

- **Cards & Surfaces (`12px` / `0.75rem`):** Applied to hospital cards, blood donation request panels, and input fields. Conveys stability and structural balance.
- **Buttons & Chips (`24px` / Full Pill):** Applied to blood-type selection filters, primary call-to-actions, and status pills. The rounded form communicates human warmth and touch-target certainty.
- **Small Badges (`6px`):** Used for blood quantity tags and urgent count indicators.

## Components

### Buttons
- **Primary Button:** Full-pill (`24px` radius), min-height `48px`, background `#D32F2F`, text `#FFFFFF` (Cairo SemiBold 14px). Pressed state shifts to `#B71C1C`.
- **Outlined Button:** Border `1.5px` solid `#D32F2F`, background transparent, text `#D32F2F`.
- **Urgent Action Button:** Primary red button paired with a pulsing notification badge dot on the right side (RTL start).

### Blood-Type Filter Chips
- **Types:** `A+`, `A-`, `B+`, `B-`, `AB+`, `AB-`, `O+`, `O-`.
- **Unselected:** Border `1px` solid `#E0E0E0`, background `#FFFFFF`, text `#212121`.
- **Selected:** Border `1.5px` solid `#D32F2F`, background `#FFEBEE`, text `#D32F2F`, font weight SemiBold. Pill-shaped (`24px` radius) with `12px` horizontal padding.

### Hospital Emergency Cards
- **Structure:** Surface `#FFFFFF`, corner radius `12px`, border `1px` solid `#E0E0E0`.
- **Urgency Indicator:** A vertical `4px` stripe on the right border (RTL start) in `#D32F2F` for urgent requests or `#2E7D32` for routine requests.
- **Header:** Hospital name in Title-MD (Cairo SemiBold), accompanied by distance in kilometers (e.g., "مستشفى أسوان الجامعي • 2.4 كم").
- **Content:** Blood type pill tags, required unit count, and a direct "تبرع الآن" (Donate Now) action button.

### Urgent Status Badges
- **Pill Badge:** Height `24px`, background `#FFEBEE`, text `#D32F2F`, label size `12px` Bold with an icon indicator (e.g., "حالة حرجة" / Critical Case).

### Search & Text Inputs
- **Container:** Height `48px`, radius `12px`, background `#FFFFFF`, border `1px` solid `#E0E0E0`.
- **Focus State:** Border `2px` solid `#D32F2F`.
- **RTL Setup:** Search icon placed at the far right, clear button at the far left, placeholder text aligned right.

### Bottom Navigation Bar
- **Items:** الرئيسية (Home), البحث (Search), الخريطة (Map), الطلبات (Requests), حسابي (Profile).
- **Design:** Elevated surface (`#FFFFFF`), top ambient shadow, height `64px`. Active icon and label use `#D32F2F` with an optional pill indicator behind the active tab icon (`#FFEBEE`). Inactive items use `#757575`.