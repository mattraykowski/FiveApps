# Design System: Five Apps — Frontier Terminal & Record Sheet

**Stitch project:** Five Apps Wargame Companion (`projects/13968522390274560889`)
**Stitch design system:** "Five Apps - Design System"

This file is the source of truth for how Five Apps looks. Use it to restyle existing
LiveViews, to build new ones, and as context when prompting Stitch for new screens.
Exact token values come from the Stitch design system. Sections 6–9 explain how those
tokens map onto this Phoenix / Tailwind v4 / DaisyUI 5 codebase.

---

## 1. Visual Theme & Atmosphere

A **well-worn starship terminal crossed with a printed tabletop record sheet**. The UI
should feel like a ship's logbook and crew manifest, never a corporate SaaS dashboard.

- **Dark-first, utilitarian, high-legibility.** The default is a deep space-charcoal canvas
  with warm amber and cool teal accents, like a console readout.
- **Dense but glanceable.** Players look at it between dice rolls. Stats sit in tight
  boxed grids with uppercase micro-labels above large numbers, and status is never
  ambiguous.
- **Etched, not floating.** Structure comes from 1px hairline rules and tonal surface
  steps, not drop shadows. Primary panels have a **clipped top-right corner** (chamfer),
  like a physical data slate.
- **Faint terminal grid.** The page canvas carries a barely-visible 32px grid
  (`rgba(128,138,156,0.05)` hairlines) that suggests graph paper or a console overlay.
- **Two themes, one structure.** *Starship Terminal* (dark, default) and *Printed Sheet*
  (light, for bright game rooms or printing). Both use the identical grid and layout and
  change only colour.
- **Multi-game ready.** `primary` and `secondary` are the active game system's accent
  slots: amber and teal for *Five Parsecs*, swappable for future titles such as *Five
  Leagues From the Borderlands*.

## 2. Color Palette & Roles

Colours follow Material 3 roles. Every role exists in both themes. Write markup against
the **role**, never a hex value.

### Accents

| Role | Terminal (dark) | Printed (light) | Used for |
|---|---|---|---|
| **Frontier Amber** `primary` | Warm signal amber `#FFB964` | Burnt amber ink `#875300` | Primary actions, active nav tab, campaign telemetry (turn, combat bonus), leader card border |
| `on-primary` | `#472A00` | `#FFFFFF` | Text on primary buttons |
| `primary-container` | Molten amber `#E59524` | `#E59524` | LEADER badge fill, "moderate" threat chips |
| `on-primary-container` | `#2B1700` | `#3B2200` | Text on primary-container |
| **Telemetry Teal** `secondary` | Bright console teal `#44E2CD` | Deep sea teal `#006B5F` | Links, secondary (outline) buttons, focus rings, world and ship data, Luck stat |
| `on-secondary` | `#003731` | `#FFFFFF` | Text on secondary fills |
| `secondary-container` | `#03C6B2` | `#62FAE3` | Rare. Strong teal highlights |
| **Scanner Blue** `tertiary` | Pale sky `#7BD0FF` | Ocean blue `#00668A` | Informational callouts |
| `tertiary-container` | `#2BB2EB` | `#2BB2EB` | Info chips |

### Status

| Role | Terminal (dark) | Printed (light) | Used for |
|---|---|---|---|
| **Muted Crimson** `error` | Soft coral `#FFB4AB` | Signal red `#BA1A1A` | Destructive buttons, Sick Bay card border, high-threat rival border, validation errors |
| `on-error` | `#690005` | `#FFFFFF` | Text on error fills |
| `error-container` | Dried-blood maroon `#93000A` | Blush `#FFDAD6` | SICK BAY and HIGH THREAT badge fills |
| `on-error-container` | `#FFDAD6` | `#93000A` | Text on error-container |
| **Field Green** `success` | Mint signal `#4CC38A` | Forest ink `#1B6B45` | Healthy, ready and available states |
| `success-container` | Deep moss `#0F3D26` | Pale mint `#D1FAE5` | READY, ACTIVE, PERMIT HELD badge fills |
| `on-success-container` | `#A7F3D0` | `#064E3B` | Text on success-container |

### Surfaces (tonal elevation, lowest to highest)

| Role | Terminal (dark) | Printed (light) | Used for |
|---|---|---|---|
| `surface` / `background` | Deep space blue-black `#0F141C` | Off-white paper `#F4F5F7` | Page canvas (with terminal grid) |
| `surface-container-lowest` | Void black `#090E16` | Pure white `#FFFFFF` | Stat boxes, inputs, nested items in panels (patron/rival entries, gear) |
| `surface-container-low` | Hull charcoal `#171C24` | Pale steel `#ECEFF4` | Panels and cards, app header bar |
| `surface-container` | `#1B2028` | `#E4E8F0` | Table headers, XP stat box, secondary info blocks |
| `surface-container-high` | Bulkhead grey `#252A33` | `#DCE1EC` | Modals and drawers, active nav tab fill, row hover (50%) |
| `surface-container-highest` | `#30353E` | `#D2D8E4` | KIA badge fill, numeric count badges |
| `on-surface` | Cool console white `#DEE2EE` | Ink slate `#171C24` | Primary text |
| `on-surface-variant` | Faded steel `#A7ABB6` | Warm graphite `#4A443C` | Labels, captions, secondary text, inactive nav |
| `outline` | `#727781` | `#736B61` | Strong borders: modal edges, KIA dashed card border |
| `outline-variant` | Etched hairline `#2C3139` | Paper rule `#C9C0B5` | **All default 1px borders and dividers** |
| `inverse-surface` / `inverse-on-surface` | `#DEE2EE` / `#2C3139` | `#2C3139` / `#EDF1FC` | Toasts and snackbars |

**Colour rules**
- Amber means *action and the important number*; teal means *navigation, interaction and
  data*. Don't swap them.
- Status always shows in two ways: a coloured border or treatment on the container,
  **and** a labelled badge. Never use colour alone.
- Large stat numbers default to `on-surface`. Tint a number `primary` only when it's a
  notable bonus (e.g. Combat `+1`) and `secondary` for Luck.

## 3. Typography Rules

Three families, each with one job:

- **Rajdhani** (600/700): condensed, technical frontier character. Used for every heading,
  every label, every button and every badge, almost always **UPPERCASE** with open
  tracking.
- **IBM Plex Sans** (400–700): calm, highly legible body text. Used for notes,
  descriptions, table cells and form input values. Written in sentence case.
- **JetBrains Mono** (500): serial codes, dice modifiers, weapon ranges and damage, and
  telemetry tags such as `HULL 18/20` or `SECTOR 04 • FRINGE MINING COLONY`.

| Token | Family | Size / line-height | Weight | Tracking | Used for |
|---|---|---|---|---|---|
| `display-lg` | Rajdhani | 44 / 48px | 700 | −0.5px | Landing hero |
| `display-lg-mobile` | Rajdhani | 30 / 34px | 700 | −0.25px | Landing hero on mobile |
| `headline-lg` | Rajdhani | 32 / 36px | 700 | 0 | Page titles ("CREW ROSTER"), world name, editable stat values |
| `headline-md` | Rajdhani | 24 / 28px | 600 | 0.25px | Panel titles, crew member names on cards, campaign stat values |
| `headline-sm` | Rajdhani | 20 / 24px | 600 | 0.25px | Card titles, header wordmark, stat values on cards, patron/rival names |
| `title-md` | IBM Plex Sans | 16 / 22px | 600 | 0 | Emphasised body titles |
| `body-md` | IBM Plex Sans | 14 / 21px | 400 | 0 | Default body text, inputs, table cells |
| `body-sm` | IBM Plex Sans | 12 / 18px | 400 | 0 | Captions, sub-lines under names, hints |
| `label-lg` | Rajdhani | 14 / 18px | 600 | 0.75px | Buttons, nav tabs (uppercase) |
| `label-sm` | Rajdhani | 11 / 14px | 700 | 1px | Stat labels, field labels, badges, table headers, filter chips (uppercase) |
| `mono-sm` | JetBrains Mono | 12 / 16px | 500 | 0 | Codes, modifiers, ranges |

**Rules**
- Every number (stats, credits, hull, turns, counts) uses `tabular-nums`.
- Number formats: credits `1,450 cr`, turns `Turn 07`, hull `18 / 20`, speed `5"`,
  modifiers `+1` / `+0`.
- Uppercase is set with the `uppercase` class. Source text stays in normal case (good for
  screen readers and copy edits).

## 4. Component Stylings

All corners are **taut and technical**: `2px` (`rounded-xs`; Stitch calls it `rounded-sm`), `4px` (`rounded`, the
default for controls), `6px` (`rounded-md`, panels and cards) and `8px` (`rounded-lg`,
rarely used). **Pill shapes (`rounded-full`) are reserved for status badges, count badges
and toggle switches.**

### Buttons (Rajdhani `label-lg`, uppercase, `tracking-wider`, `px-5 py-2.5`, 4px corners)
- **Primary:** solid `primary` fill with `on-primary` text. Hover drops opacity to 90%.
  One per view area, for the main verb (`Add Crew Member`, `Save Member`, `Advance Turn`).
- **Secondary:** transparent with a 1px `secondary` border and `secondary` text. Hover adds
  a 10% `secondary` tint. For navigation-type actions (`View Roster`, `Travel to New
  World`).
- **Destructive:** solid `error` fill with `on-error` text (`Mark KIA`, `Delete World`).
- **Small outline (panel action):** `px-3 py-1`, 1px `outline-variant` border, `label-sm`,
  leading icon. Hover turns the border `primary` (or `error` for rival and threat actions).
  Used in panel headers (`Add Patron`, `Add Weapon`).
- **Icon button:** 36×36px square, 4px corners, `outline-variant` border on
  `surface-container-low`. Hover turns border and icon `primary`. Must have an
  `aria-label`.
- **Disabled:** `surface-container-high` fill, `on-surface-variant` text, 50% opacity,
  `cursor-not-allowed`.
- **Focus (all):** 2px `secondary` outline, offset 2px (`error` outline on destructive).
- **Leading icons:** 18px, with an 8px gap before the label.

### Cards & Panels
- **Panel (section container):** `surface-container-low` fill, 1px `outline-variant`
  border, 6px corners, `p-5`, `gap-4`. The header row sits above a 1px `outline-variant`
  rule (`pb-3`), with a `headline-md` uppercase title, an optional `body-sm` caption, and
  the panel action on the right.
- **Chamfered panel:** the main or hero panel of a page (campaign dossier, world dossier,
  character identity) and crew cards add the **clipped top-right corner**:
  `clip-path: polygon(0 0, calc(100% - 14px) 0, 100% 14px, 100% 100%, 0 100%)`. Use it
  on at most one or two panels per view so it stays special.
- **Nested item (inside a panel):** `surface-container-lowest` fill, 1px `outline-variant`
  border, 4px corners, `p-3`/`p-4`. Used for patron and rival entries, gear items and
  world traits.
- **Interactive card:** whole card is a link or button. Hover turns the border `primary`
  (or `secondary`), and the card has a `secondary` focus ring.
- **No drop shadows** on cards, anywhere.

### Stat Boxes (the signature component)
A boxed record-sheet field: `surface-container-lowest` fill, 1px `outline-variant`
border, 4px corners, `p-2` (`p-3` when editable), centred.
- **Label:** `label-sm`, uppercase, `on-surface-variant`. Abbreviate on cards: REACT,
  SPEED, COMBAT, TOUGH, SAVVY, LUCK, XP. Use full words on the character sheet.
- **Value:** Rajdhani, `tabular-nums`. Use `headline-sm` on cards, `headline-md` on
  dashboards and `headline-lg` when editable.
- **XP** (or any derived total) uses the darker `surface-container` fill to set it apart.
- **Grid:** crew stats use `grid-cols-4 sm:grid-cols-7 gap-2` on cards and
  `grid-cols-2 sm:grid-cols-4 lg:grid-cols-7 gap-3` on the character sheet. Campaign
  summary stats use `grid-cols-3`.
- **Editable stat box:** the whole box is a `<label>`. The `<input>` inside is
  transparent and borderless with a large centred number. The box border turns `primary`
  on `focus-within`.

### Badges (status tags)
Pill-shaped, `px-2.5 py-0.5`, `label-sm` uppercase with wide tracking, optional 13px
leading icon, and `role="status"`.

| Badge | Fill / Text | Icon |
|---|---|---|
| LEADER | `primary-container` / `on-primary-container` | star |
| READY / ACTIVE / PERMIT HELD / CLEARED | `success-container` / `on-success-container` | – |
| SICK BAY (• n Turns) / HIGH THREAT | `error-container` / `on-error-container` | medical (Sick Bay) |
| KIA (• Memorialized) | `surface-container-highest` / `on-surface-variant` + 1px `outline-variant` border | – |
| MODERATE / LICENSE REQUIRED | `primary-container` / `on-primary-container` | – |
| Count (numeric) | `surface-container-high` / `on-surface`, `mono-sm`, min 22×22px | – |
| Dot | 10px circle in the status colour; needs an `aria-label` | – |

### Inputs & Forms
- **Field:** a `<label>` stacking a `label-sm` uppercase `on-surface-variant` caption
  above the control, with a `gap-1.5`.
- **Text, select and number inputs:** `surface-container-lowest` fill, 1px
  `outline-variant` border, 4px corners, `px-3 py-2`, `body-md` `on-surface` text.
  Placeholder is `on-surface-variant` at 60%. On focus the border and a 1px ring turn
  `secondary`, with no browser outline.
- **Hint / error text:** `body-sm` below the control, in `on-surface-variant` (hint) or
  `error` (error).
- **Checkboxes:** 4px corners on a `surface-container-lowest` fill, checked in `primary`
  (or `error` for dangerous flags like *Mark KIA*). Label in `label-sm` uppercase.
  Toggle switches (pill) are for view filters only.
- **Numeric fields** use Rajdhani with `tabular-nums` for the value.

### Tables
Wrapped in a panel-like container (`surface-container-low` or `surface-container-lowest`
body, 1px `outline-variant` border, 6px corners, horizontal scroll on overflow).
- **Header row:** `surface-container` fill, `label-sm` uppercase `on-surface-variant`
  headers, `px-4 py-2.5`.
- **Rows:** `outline-variant` dividers. Hover fills `surface-container-high` at 50%.
- **Cells:** names in `body-md` medium weight; numbers in `mono-sm` `tabular-nums`,
  right-aligned, with damage and modifiers in `primary`; traits in `body-sm`
  `on-surface-variant`.

### Filter Chips (view filters such as All / Leader / Sick Bay / KIA)
`px-3 py-1.5`, 4px corners, `label-sm` uppercase, with a count in the label
(`Sick Bay (1)`).
- **Active:** `primary` border, 15% `primary` tint fill, `primary` text.
- **Inactive:** `outline-variant` border, `on-surface-variant` text. Hover turns the
  border to the chip's status colour (`primary`, `error`, `outline`).

### Modals & Drawers
`surface-container-high` fill, 1px `outline` border, 6px corners, over a dark scrim. No
blur, no heavy shadow. The title is `headline-md` uppercase above a hairline rule. Actions
are right-aligned in the footer: Cancel (secondary/outline), then the primary or
destructive action.

### Flash / Toasts
`inverse-surface` fill with `inverse-on-surface` text, or a status container colour
(`success-container`, `error-container`) with a 1px matching border. 4px corners. Message
in sentence case, which matches the voice guide's pattern: "Crew member updated
successfully".

## 5. Layout Principles

- **Container:** `max-w-7xl` (1280px), centred, `px-4 sm:px-6`, `py-6`. Sections stack
  with `gap-6`.
- **Grid:** 12 columns on desktop, 8 on tablet, 1–2 stacked columns on mobile. Common
  splits: 7/5 (main / side info), 2 equal columns (patrons | rivals, crew cards), 3 equal
  columns (traits, summary stats).
- **Rhythm:** 4px base unit, 8px primary rhythm. The Stitch spacing names map onto
  Tailwind's default scale: `gutter-xs` 4px = `1`, `gutter-sm` 8px = `2`, `gutter-md`
  16px = `4`, `gutter-lg` 24px = `6`, `gutter-xl` 32px = `8`, `section` 40px = `10`,
  `page-margin` 16px = `4`. Use the normal Tailwind spacing classes.
- **Page header:** `headline-lg` uppercase title with a `body-md` `on-surface-variant`
  summary line ("6 Total Personnel • 5 Active Duty • 1 Memorialized"). Filters and the
  primary action sit on the right. A hairline rule separates it from the content
  (`pb-4 border-b`).
- **App shell:** a sticky 64px top command bar on `surface-container-low` with a hairline
  bottom border. It contains:
  - **Left:** the Five Apps wordmark (with a chamfered dice-pip logo), a `/` separator,
    and the current campaign name in `primary` `headline-sm`.
  - **Centre:** campaign nav tabs in `label-lg` uppercase. The active tab has a
    `surface-container-high` fill, a 1px `primary` border, `primary` text and
    `aria-current="page"`.
  - **Right:** the theme toggle and a Campaigns link (or the page's primary action, e.g.
    `Save Member`).
  - **Mobile:** the tabs move to a 3-column sub-nav row under the header, with a 2px
    `primary` underline on the active tab.
- **Detail pages** replace the breadcrumb with a back button (`← Roster`, small outline
  style) next to a `primary` title ("Mira Vance • Character Sheet").
- **Motion:** crisp and mechanical. State changes take `100ms` ease-out; surfaces enter in
  `200ms cubic-bezier(0.2,0,0,1)` and exit in `150ms cubic-bezier(0.3,0,1,1)`. Animate
  only `transform`, `opacity` and colour. Honour `prefers-reduced-motion`.

---

## 6. Voice & Content

- **Tone:** direct, tactical, atmospheric. A logbook, not a SaaS dashboard.
- **Uppercase (Rajdhani):** section headers, stat labels (`REACTIONS`, `COMBAT SKILL`,
  `HULL PTS`), status tags (`LEADER`, `SICK BAY`, `KIA`), buttons and nav.
- **Sentence case:** notes, descriptions, hints, flash messages.
- **Action labels:** specific verb + object: `New Campaign`, `Add Crew Member`,
  `Advance Turn`, `Save Member`, `Log Rival`, `Mark KIA`. Avoid generic labels like
  "Submit" or "OK".

## 7. Domain State → Style Map

How the app's data should render. Use these mappings everywhere for consistency.

| Data | Container treatment | Badge |
|---|---|---|
| Crew member `is_leader` | Card border **2px `primary`**, chamfered | LEADER (star) |
| Crew member `is_sick_bay` | Card border 1px `error`, chamfered | SICK BAY (medical icon) |
| Crew member `is_kia` | Card fill `surface-container` at 70%, **dashed** 1px `outline` border, no chamfer, name `line-through` in `on-surface-variant` | KIA • MEMORIALIZED |
| Crew member (active, none of the above) | Default card (1px `outline-variant`), chamfered | READY (optional) |
| Species display | `body-sm` sub-line under the name: `Primary Alien (K'Erin) • Class` | – |
| World `license_requirement: :no` | – | NO LICENSE: KIA-style neutral badge |
| World `license_requirement: :yes` | – | LICENSE REQUIRED: `primary-container` badge |
| World `license_requirement: :yes_and_obtained` | – | PERMIT HELD: `success-container` badge |
| World `invading_force` / `war_progress` set | Nested "Invasion Status" item with 1px `error` border | INVADED: `error-container` |
| World | One sheet panel per world. No chamfer: a campaign can list several worlds, and the chamfer is reserved for a page's single hero panel | – |
| Local rival | Nested item; `rival_type` as the `headline-sm` title, notes as body | – (the app doesn't track threat level yet; the Stitch HIGH THREAT / MODERATE badges are for later) |
| Local patron | Nested item; name in `secondary` `headline-sm`, benefit as body | – |
| Campaign status `:creating` | – | CREATING: `primary-container` |
| Campaign status `:active` | – | ACTIVE: `success-container` |
| Campaign status `:abandoned` | Card muted like KIA (dashed `outline` border) | ABANDONED: KIA-style neutral badge |

When a crew member has several statuses (e.g. leader **and** sick bay), show every badge.
Use the most severe container treatment: KIA, then Sick Bay, then Leader.

## 8. Implementation in This Codebase

The app uses **Tailwind v4 + DaisyUI 5** (themes defined in `assets/css/app.css`, switched
with `data-theme`, and controlled by the existing `theme_toggle` in
`lib/five_apps_web/components/layouts.ex`). Stitch exports use paired `light-*` /
`dark:dark-*` classes. In this app, **every token is a single theme-aware name**.

### Themes
All tokens live in `assets/css/app.css`. Each colour role is defined **once** as
`light-dark(<Printed Sheet>, <Starship Terminal>)` inside `@theme static`, and the active
theme is picked by `color-scheme`:

- `data-theme="dark"` = **Starship Terminal**
- `data-theme="light"` = **Printed Sheet**
- no `data-theme` ("system" on the toggle) follows the OS preference

The existing `theme_toggle` in `layouts.ex` and the `<head>` script in
`root.html.heex` set `data-theme`, so they need no changes. To change a colour, edit its
single `light-dark()` line. There are no separate theme blocks to keep in sync.

### Token naming (theme-aware Tailwind colours)
Every Material role from section 2 is available as a Tailwind colour **with the same
name**. Its value comes from the active theme:
`bg-surface-container-low`, `bg-surface-container-lowest`, `text-on-surface-variant`,
`border-outline-variant`, `bg-primary-container`, `text-on-error-container`, and so on.

DaisyUI's own semantic colours point at the same values. Use whichever name reads better,
but prefer the Material role in new markup:

| DaisyUI | Material role |
|---|---|
| `primary` / `primary-content` | `primary` / `on-primary` |
| `secondary` / `secondary-content` | `secondary` / `on-secondary` |
| `accent` / `accent-content` | `tertiary` / `on-tertiary` |
| `info` | `tertiary` |
| `success` / `success-content` | `success` / `on-success` |
| `warning` / `warning-content` | `primary-container` / `on-primary-container` |
| `error` / `error-content` | `error` / `on-error` |
| `neutral` / `neutral-content` | `surface-container-highest` / `on-surface` |
| `base-100` | `surface` (page canvas) |
| `base-200` | `surface-container-low` (panels) |
| `base-300` | `surface-container-high` (modals, raised) |
| `base-content` | `on-surface` |

DaisyUI shape variables: `--radius-field: 4px`, `--radius-box: 6px`,
`--radius-selector: 4px` (add `rounded-full` explicitly on badges and toggles),
`--border: 1px`, `--depth: 0`, `--noise: 0`.

**Converting Stitch markup:** replace each `light-X dark:dark-X` pair with `X`
(e.g. `bg-light-surface-container-low dark:bg-dark-surface-container-low` becomes
`bg-surface-container-low`). Typography classes (`font-headline`, `font-label`,
`font-body`, `font-mono`, `text-headline-md`, `text-label-sm`, …) and motion classes
(`duration-state-change`, `ease-state-change`, …) keep their Stitch names, so the rest of
the markup ports unchanged.

### Fonts
**Rajdhani** (600, 700), **IBM Plex Sans** (400, 500, 600, 700) and **JetBrains Mono**
(500) load from Google Fonts in `root.html.heex`. The `<body>` defaults to `font-body` on
`surface` with the terminal grid.

### Utilities
- `terminal-grid`: page canvas grid background (section 1). Already on `<body>`.
- `chamfer-tr`: clipped top-right corner (section 4).
- `duration-state-change` / `duration-surface-enter` / `duration-surface-exit`, plus
  matching `ease-*` utilities: the motion tokens from section 5.
- Tailwind radius names: `rounded-xs` 2px, `rounded` 4px, `rounded-md` 6px, `rounded-lg`
  8px. When porting Stitch markup, change `rounded-sm` to `rounded-xs`.
- Never interpolate class names (`"text-#{token}"`), because Tailwind's scanner can't
  see them. Write the full class in the source, or use `var(--color-*)` in a style.

### DaisyUI components
DaisyUI picks up the theme through variables mapped in `app.css` (the table above).
`<.button>`, `<.form_input>` and the other wrappers in
`lib/five_apps_web/components/daisy_ui_components/` render to spec without extra classes:
- buttons use Rajdhani uppercase;
- inputs, selects and textareas fill with `surface-container-lowest`;
- fieldset labels use `label-sm` uppercase;
- shadows and depth are off.

| Use | Markup |
|---|---|
| Primary action | `<.button color="primary">` |
| Secondary / navigation action | `<.button color="secondary" outline>` |
| Destructive action | `<.button color="error">` |
| Small panel action | `<.button size="sm" outline>` with a leading `<.icon>` |

### Record-sheet components
`FiveAppsWeb.Components.RecordSheet` (`lib/five_apps_web/components/record_sheet.ex`) is
imported into every LiveView and component. It covers the patterns DaisyUI lacks:

| Component | Purpose |
|---|---|
| `<.panel>` | Section container with header rule, `title`, `caption` and `:actions` slot; `chamfer` attr |
| `<.stat_box>` | Label + tabular value; `size` (sm/md/lg), `tone` (default/primary/secondary/error/muted); pass `field` for the editable variant |
| `<.status_badge>` | Badges from section 7: `:leader`, `:sick_bay`, `:kia`, `:ready`, `:creating`, `:active`, `:abandoned`, `:no_license`, `:license_required`, `:permit_held`, `:invaded`, `:available`, `:planned` (game systems); optional `label` override |
| `<.page_header>` | Title, `:subtitle` summary line, `:actions`, bottom rule |
| `<.filter_chip>` | Toggle chip with `count`, `active` (sets `aria-pressed`) and hover `tone` |
| `<.icon_button>` | Square bordered icon button; `label` (required) is its accessible name and tooltip; `danger` hovers in error; `size="sm"` for table rows |

`<.empty_state>` renders the dashed placeholder for an empty list or a filter with no
matches.

**Dialogs and forms.** Every modal uses `<.dialog>`. Inside it, use DaisyUI's
`<.simple_form>` and `<.input>` for fields, which already follow the input spec.

| Component | Purpose |
|---|---|
| `<.dialog>` | Modal on `surface-container-high` with a 1px `outline` border, titled header and square close button. `size` md/lg; `tone="danger"` adds the warning mark. Render with `:if`, and pass `on_cancel` |
| `<.form_section>` | A titled group of fields: a fieldset with an uppercase micro-label legend over a hairline (Identity, Stats, Status, …) |
| `<.dialog_actions>` | The right-aligned footer row, placed inside the form: an outline Cancel, then the primary or destructive action |

- **Editable stats:** use `<.stat_box field={...}>`, not plain number inputs.
- **Checkboxes:** take `color`: `primary` for positive flags (Crew Leader), `error` for
  dangerous ones (Sick Bay, KIA).
- **Flash toasts:** rendered by `flash_group` in the shell. They use the status container
  colours with a matching 1px border, so pages need nothing extra.

Domain components are built on top of these, one module per area:

| Module | Components / helpers |
|---|---|
| `FiveAppsWeb.Components.Campaigns` (`components/campaigns.ex`) | `<.campaign_card>`: chamfered log card with status, turn / story points / difficulty (Hardcore and Insanity in error), victory condition, crew size and latest world; abandoned campaigns are dimmed and open as an archive; `difficulty_label/1` |
| `FiveAppsWeb.Components.Worlds` (`components/worlds.ex`) | `<.world_sheet>`: license and invasion badges, trait boxes, notes, error-bordered invasion block, patron and rival entries; `<.world_brief>`: compact preview (badges, trait chips, contact names, link to the World Sheet) for dashboards; `trait_list/1` (splits the free-text traits on commas and newlines), `license_status/1`, `worlds_summary/1` |
| `FiveAppsWeb.Components.Crew` (`components/crew.ex`) | `<.crew_card>` (section 7 treatments, stat grid, details, weapons), `<.weapons_table>`, `<.crew_manifest>` (compact roster rows with badges and a `CS +1 • T4` brief, for dashboards); `species_label/1`, `modifier/1` (`+1`), `range_label/1` (`24"`), `crew_counts/1`, `crew_summary/1` |

### App shell
`<Layouts.app {assigns}>` (`lib/five_apps_web/components/layouts.ex`) renders the command
bar from section 5:
- the logo and wordmark;
- the campaign name, when a `campaign` assign is present;
- the theme toggle, the Campaigns link and the account menu (or Sign In / Sign Up);
- the `max-w-7xl` page container.

Campaign pages pass `:nav` slot items, which render as the desktop campaign nav and the
mobile sub-nav. Mark the current one `active`. Nav items are links (`patch` or
`navigate`), so every section has its own URL. Campaign tabs use `?tab=`:

    <:nav patch={~p"/campaigns/#{@campaign.id}?tab=crew"} active={@active_tab == "crew"}>
      Crew Roster
    </:nav>

Pages don't add their own outer container or top margin: the shell's `<main>` already
provides the padding and `gap-6` section rhythm. Set `page_title` on each LiveView; the
browser tab shows "<page_title> · Five Apps".

### Authentication pages
Sign in, register, password reset, confirmation and the magic-link page are rendered by
AshAuthentication Phoenix, outside the app shell. They are styled only through
`FiveAppsWeb.AuthOverrides` (`lib/five_apps_web/auth_overrides.ex`), which sets token classes
on each component: a chamfered `surface-container-low` panel on the terminal grid, a
"Five Apps" text banner, label-sm field labels, `surface-container-lowest` inputs with a
secondary focus ring, and primary buttons. Don't fork the auth LiveViews to restyle them.
The magic-link request button shares the password form's submit class, so both are primary.

### Living style guide
In dev, **`/dev/design`** renders every colour role, the type scale, the record-sheet
components and the DaisyUI controls. Use its theme toggle to check both themes. Add any
new shared component to it.

### Icons
The app uses **Heroicons** (`hero-*` classes). Stitch screens use Material Symbols. Map
them like this:

| Stitch (Material Symbols) | App (Heroicons) |
|---|---|
| `star` (leader) | `hero-star-solid` |
| `medical_services` (sick bay) | `hero-heart-solid` |
| `add` | `hero-plus` |
| `person_add` | `hero-user-plus` |
| `arrow_forward` / `arrow_back` | `hero-arrow-right` / `hero-arrow-left` |
| `close` | `hero-x-mark` |
| `contrast` (theme toggle) | `hero-sun` / `hero-moon` / `hero-computer-desktop` |
| `rocket_launch` | `hero-rocket-launch` |
| edit / delete | `hero-pencil-square` / `hero-trash` |

## 9. Do & Don't

**Do**
- Show status two ways: a container treatment plus a labelled badge.
- Use `tabular-nums` on every number. Keep stats in boxed grids.
- Use 1px `outline-variant` hairlines and tonal surfaces for structure.
- Keep one primary (amber) button per area, and use outline buttons for everything else.
- Check every view in **both** themes.

**Don't**
- Use drop shadows, glassmorphism, blur or gradients on surfaces.
- Use pill shapes on buttons, cards or inputs.
- Hard-code hex colours or use paired `light-*`/`dark:*` classes.
- Use the chamfer on every panel.
- Write uppercase text in the source. Use the `uppercase` class instead.
- Mix in other accent colours (purple, pink, etc.). Amber, teal, crimson and green are
  the whole vocabulary.

## 10. Reference Screens (Stitch)

Each screen exists in Terminal (dark) and Printed Sheet (light):

1. Landing / Home
2. Campaign List
3. Campaign Dashboard
4. Crew Roster
5. Crew Member Detail & Edit
6. World Sheet
7. New Campaign Wizard
