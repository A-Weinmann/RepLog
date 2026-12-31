# RepLog — Design and UI quality

Binding specification for all developers. Soft Industrial Glass. Implementation and outstanding checks: [Architecture](architecture.md), [Roadmap](roadmap.md). Usability and accessibility take precedence.

## Design vision

The app should feel like an architecturally designed training instrument: calm, precise, premium and personal. It combines Soft Minimalism, slightly industrial geometric typography, understated glass materiality and sculptural illustrations.

- **Soft:** warm or mineral surfaces, diffuse lighting, generous whitespace.
- **Industrial:** geometric typography, precise alignment, clear grids, functional data visualization.
- **Glass:** frosted-glass bodies with muscles visible beneath the surface; selected translucent UI layers, no excessive transparency.
- **Clay:** fitness equipment resembling simplified architectural presentation models.
- **Personal:** eight equally important themes whose colors consistently influence the interface and illustrations.
- **Functional:** one-handed gym use, fast, high-contrast and offline-capable.

**Priorities:** usability and accessibility > information hierarchy > consistency > visual effects. No decoration that makes training harder.

Non-goal: copying Apple Fitness or other apps. The inspiration is the subtle optical material effect of glass, not another app's interface.

## Color and themes

### Approved light color palettes

The six original palettes (01, 03, 04, 06, 08, 09) remain exactly as they are. At the user's request, 10 Ice Blue and 11 Graphite are added. IDs are stable and must not be renumbered.

| ID / technical key | Theme | Background | Surface | Tint | Accent | Ink |
|---|---|---|---|---|---|---|
| 01 sage | Sage & Limestone | #F2F0EA | #E3E1D9 | #C7CBBE | #849779 | #30362F |
| 03 concrete | Warm Concrete | #F3F0EB | #DDD8CF | #B5AEA2 | #8C8172 | #302D29 |
| 04 olive | Olive & Sand | #F5F1E7 | #E5DDCC | #C5C6A7 | #777F50 | #30342A |
| 06 terracotta | Terracotta & Chalk | #F6F1EB | #E8DDD3 | #D5B6A6 | #B47B65 | #3D302B |
| 08 lavender | Titanium & Lavender | #F3F2F6 | #E1DFE8 | #C4C1D2 | #89839F | #34323D |
| 09 indigo | Indigo & Porcelain | #F2F0F8 | #E3DFF0 | #BCB4D8 | #6553A6 | #29243F |
| 10 iceblue | Ice Blue | #EFF5F8 | #DCE8EF | #B8D5E4 | #5793B3 | #233C4D |
| 11 graphite | Graphite | #F0F1F2 | #DDE0E2 | #B9BFC4 | #717A82 | #282D31 |

- Sage: limestone white and sage green, calm and organic; **proposed default theme**.
- Concrete: warm concrete, stone and taupe, architectural and neutral.
- Olive: sand and olive green, earthy and sporty.
- Terracotta: chalk and muted clay, warm and Mediterranean.
- Lavender: mineral gray with understated lavender, soft and elegant.
- Indigo: porcelain-like white with a clearly recognizable blue-violet accent. Richer and cooler than Lavender, without neon or garish gradients.
- Ice Blue: cool ice blue, mineral steel blue, light clear surfaces.
- Graphite: neutral, industrial-looking gray tones ranging from porcelain to anthracite.

### Dark variants (draft values)

Each theme has its own dark mode; do not simply invert the light colors. These additional values define an initial implementable direction and must be checked again against actual rendering.

| Key | Background | Surface | Tint | Accent | Ink |
|---|---|---|---|---|---|
| sage | #171C18 | #242C25 | #3B493D | #AEC4A4 | #E8EEE5 |
| concrete | #1C1A18 | #2B2824 | #484137 | #C5B5A0 | #F0EAE2 |
| olive | #1B1E16 | #292D22 | #424932 | #C4CD8B | #EEF0DF |
| terracotta | #211917 | #302421 | #503830 | #E2A38B | #F5E6DF |
| lavender | #1C1B24 | #292733 | #423E50 | #C1B6DC | #EEEAF5 |
| indigo | #191628 | #272237 | #40365C | #B0A0F2 | #F0ECFF |
| iceblue | #14212A | #202F3A | #344E60 | #9ACBE6 | #E6F2F9 |
| graphite | #17191B | #24282C | #3B4146 | #AEB7BE | #E9ECEF |

### Semantic design tokens

No hardcoded hex values in screens or UI components. All colors come from the central theme provider, independent of framework and platform.

| Token | Purpose / rule |
|---|---|
| color.background | Page background |
| color.surface | Secondary surface / related content area |
| color.surfaceElevated | Slightly elevated surface; derive from theme and mode |
| color.tint | Decorative material color, chart background, neutral muscle regions |
| color.accent | Selection, active states, charts, muscle highlights |
| color.textPrimary | Ink |
| color.textSecondary | Graduated Ink color; text contrast ≥ 4.5:1 on intended surfaces |
| color.accentText | Separately contrast-tested accent text color; not automatically Accent |
| color.actionPrimary | Ink, fully opaque |
| color.onActionPrimary | Background |
| color.border | Subtle dividers; ≥ 3:1 for functional boundaries |
| color.focusRing | Clearly visible focus ring, ≥ 3:1 against adjacent surface |
| color.glassFill / glassBorder | Mode-dependent translucent surface and edge |
| color.muscleNeutral / Secondary / Primary | Neutral material, muted accent, distinct accent |
| color.machineFrame / Padding / Grip | Neutral frame, theme-dependent padding, neutrally dark grip |
| color.success / warning / error | Dedicated semantic status colors; do not confuse with selected accent |

Do not blindly use accent colors for small text on light backgrounds. Primary buttons default to Ink with Background as their text color; calculate a suitable contrasting color separately for accent buttons. Do not convey status through color alone: add text and/or a symbol. No rainbow-colored charts for a single data series.

WCAG AA contrast targets: normal text ≥ 4.5:1, large text ≥ 3:1, relevant UI boundaries and graphical information ≥ 3:1. On glass, check the actual composited color in the least favorable background state. Light Tint colors alone do not sufficiently encode important information.

### Settings and theme behavior

- Section **Settings → Appearance**.
- Eight visual theme cards with names, color strips and a clear selection indicator; no hidden theme selection.
- Appearance mode: Light / Dark / System (default: System).
- Theme applies globally: navigation, screens, dialogs, charts, image masks, muscle groups, timers and machine padding.
- Immediate preview upon selection; no app restarts or loading screen.
- Persist selection locally and restore it before the first visible frame on startup. Changing the theme does not change workout data.
- Glass effects: Off / Subtle (default) / Enhanced; respect reduced transparency and system settings.
- Animations: respect system reduced-motion setting; optionally allow disabling.
- No import or account requirement for visual personalization.

Proposed configuration model (framework-neutral):

```ts
type ThemeId = 'sage' | 'concrete' | 'olive' | 'terracotta' | 'lavender' | 'indigo' | 'iceblue' | 'graphite';
type Appearance = 'light' | 'dark' | 'system';
type GlassLevel = 'off' | 'subtle' | 'enhanced';

interface AppearanceSettings {
  theme: ThemeId;
  appearance: Appearance;
  glass: GlassLevel;
  reduceMotion: boolean;
}

const defaults: AppearanceSettings = {
  theme: 'sage',
  appearance: 'system',
  glass: 'subtle',
  reduceMotion: false, // System setting takes precedence
};
```

### Brand logo — RepLog

The name RepLog remains (repetitions + training log). At the user's explicit request, the monogram is the exact R outline from locally bundled Manrope ExtraBold (wght 800), without a separately colored leg: monochrome Ink on a mineral Tint surface. No accent color in the logo, gradients or third-party brands. The geometry is identical across all variants. In the app, the vector logo follows the active theme including light/dark. On Android, eight adaptive launcher icons follow the selected palette (light brand variant); the launcher may cache its rendering or tint it at system level. Changing the app icon must not change the app ID or workout data.

## Typography — Manrope exclusively

Manrope is the font family chosen by the user. Geometric, slightly blocky, industrial-architectural but friendly. No additional accent or monospace font without approval. Bundle the font locally (including its license), without network dependency. Support native font size scaling.

| Token | Size (sp / pt, scaled) | Weight | Line height | Use |
|---|---:|---:|---:|---|
| display | 52 | 800 | 1.10 | Key metrics |
| title | 32 | 700 | 1.18 | Page title |
| heading | 23 | 700 | 1.25 | Exercise name / section |
| subheading | 18 | 600 | 1.35 | Cards, subtitles |
| body | 16 | 400 | 1.50 | Reading text |
| label | 14 | 600 | 1.4 | Labels, tables |
| button | 16 | 600 | 1.35 | Primary actions |
| caption | 12 | 500 | 1.40 | Additional information, units |

- Use tabular numerals for measurements where supported. Align decimal places consistently; units are distinctly smaller and immediately adjacent to the value.
- German localization, e.g. “82,5 kg”. Avoid inconsistent terminology.
- Use uppercase only sparingly for short labels. No unnecessary tags, eyebrows, slogans or decorative numbers.
- No clipped titles; allow the layout to wrap when system text size is increased.

## Layout, form and material

### Geometry

Spacing tokens in logical pixels/dp: 4, 8, 12, 16, 24, 32, 48.
- Page margin: typically 20 dp; 16 dp on small displays, 24–32 on larger ones.
- Between sections: 24–32 dp; between related elements: 8–12 dp.
- Card padding: 16–20 dp.
- Radius: 8 dp for small controls, 12 dp for inputs, 16 dp for standard surfaces, 24 dp for large illustration panels. Pill shapes exclusively for navigation, chips and timers where functional.
- Touch target at least 48 × 48 dp; enough space between neighboring actions.
- Icons: a consistent geometric outline set, typically 24 dp with a 1.5–2 dp stroke.
- Account for safe areas, keyboard, display cutouts and large text sizes.
- Scrollable content must not be covered by bottom navigation or a fixed CTA.

### Glass as a material, not decoration

| Layer | Material |
|---|---|
| Page background | Matte, calm theme surface |
| Lists / text / inputs | Predominantly opaque and easy to read |
| Muscle body | Frosted glass, visibly translucent |
| Equipment illustrations | Matte clay, not glass |
| Bottom navigation | Floating glass bar with subtle blur |
| Floating rest timer / dialog | Slightly translucent; opaque fallback |
| Statistics surfaces | Barely noticeable material effect |
| Primary button | Opaque, clear boundary |

Starting values (adjust after rendering):
- Glass fill derived from theme background: Subtle 82% opacity, Enhanced 70% (light/dark). A slightly brighter, also translucent illuminated edge at the top and left makes material depth visible. Off or system high contrast = opaque Surface without filter.
- Actual background blur confined to the glass surface (sigma 14 / 24 dp). Scroll content is truly rendered behind bottom navigation and the floating workout dock; extra scroll padding keeps the last action accessible above the dock. Preserve keyboard/safe-area spacing.
- In the appearance preview, provide a small layered, theme-colored material sample directly showing the difference between Off, Subtle and Enhanced; no broad blur filters on lists.
- 1 dp edge, soft light reflection, no visible neon glow.
- Shadows only on actually floating elements, e.g. 0/6/24 at approx. 8% opacity in light mode; prefer a subtle edge in dark mode.
- Replace blur with an opaque surface on weaker devices. Do not sacrifice smooth animation for effects.
- No full-page glass filters, extensive gradients or chromatic reflections.

## Screen blueprint — specific layouts

These layouts are references for features once implemented in the project. Do not add unsolicited product features or sample data as real data. Adapt names to the actual data model. Example values only illustrate the concept. The translated screen sketches illustrate the intended English wording; the actual app localization is a separate task.

### Home / Today

```text
┌────────────────────────────────────┐
│ Today                            ⚙ │
│ Sunday, December 27                │
│                                    │
│ Upper Body A                       │
│ 6 exercises · 55 min               │
│ [Frosted glass body]               │
│ [ Start workout ]                  │
│                                    │
│ This week                   3 / 4  │
│ ━━━━━━━━━━━━ ━━━━                  │
│                                    │
│ Last session                       │
│ Chest press               65 kg    │
│ Lat pulldown              70 kg    │
│                                    │
│ ╭────────────────────────────────╮ │
│ │    Today   Workout   Analysis  │ │
│ ╰────────────────────────────────╯ │ ← floating glass
└────────────────────────────────────┘
```

Primary CTA immediately discoverable. One body hero or meaningful workout overview, not many small tiles of equal weight. If no plan exists, offer “Create workout” instead (“Training erstellen” in German). Adapt navigation to the existing app structure rather than duplicating it unnecessarily.

### Exercise catalog

- Page title “Exercises”, search input, optional horizontal muscle/equipment filters.
- Vertical list: 64–80 dp clay thumbnail, exercise name, muscle group, optional equipment category, clear access to details.
- Use dividers/spacing instead of presenting each row as a large floating card.
- “Add exercise” as a clear action; photo capture easily accessible.
- Meaningful states for loading, no matches, no exercises and AI generation.

### Exercise detail

```text
┌────────────────────────────────────┐
│ ‹ Exercises                      ⋯ │
│ Chest press                        │
│ Chest · Triceps                    │
│ ┌────────────────────────────────┐ │
│ │       Architectural Clay       │ │
│ │        EQUIPMENT RENDER        │ │
│ └────────────────────────────────┘ │
│ Target muscles                     │
│ [Glass body]    Chest (primary)    │
│ [front/back]   Triceps (secondary) │
│                                    │
│ Last workout                       │
│ 65 kg                       3 × 10 │
│                                    │
│ [ Add to workout ]                 │
└────────────────────────────────────┘
```

Equipment rendering on a calm surface, image height typically 180–230 dp, no complex backgrounds. Do not show the body at full size simultaneously if it displaces workout data. Provide accessible original photo/illustration switching when both exist.

### Active workout (most important screen)

```text
┌────────────────────────────────────┐
│ ‹ Push                     +  ≡  × │
│ Workout duration            1 / 6  │
│ 00:35:12                   7 sets  │
│                                    │
│ Chest press            3/3 Done    │
│ Shoulder press         0/3      ⌄  │
│ Triceps pushdown       1/3      ⌃  │
│ Rest: 90 s                 [Start] │
│ Set     Last           kg/reps   ✓ │
│ 1       20×10          25×10     ✓ │
│ 2       20×10          25×10     ○ │
│ [ Complete set ]                   │
│ Next exercise                      │
│ ╭────────────────────────────────╮ │
│ │ 00:01:24   −15 s  +15 s     »  │ │
│ ╰────────────────────────────────╯ │
│ [ End workout ]                    │
└────────────────────────────────────┘
```

- All exercises in the current workout in one vertically scrollable list with equipment thumbnail, set progress and independently expandable set details. Edit any exercise without changing order or the plan template. Optionally reorder through the existing menu.
- Edit weight and repetitions in a few taps, with an appropriate numeric keyboard; clearly distinguish previous values from the current set. Confirmation visible immediately after a successful save.
- Total duration (since workout start, including rests) and a global rest timer accessible independently of scrolling. Countdown continues correctly across navigation and background states. Adjust the current rest by ±15 s or skip it; set the rest duration per exercise for upcoming sets in the current workout and start it manually if needed.
- Primary action for the relevant set within the exercise, end-workout action in the lower thumb zone. Illustrations aid recognition without competing with input data.
- No decorative status bars, dots or placeholders pretending to be actual performance data.

### Analysis / progress

- Show a meaningful metric with its time period first, then the chart and comparison.
- Line/bar charts with axes, units and named time periods; sparing use of accent color, distinguishable comparison series.
- Muscle heatmap with front/back toggle and legend; explain how training load was calculated.
- When data is sparse, provide a clear explanation instead of fabricated curves. Restrained readable tables as needed.

### Appearance

```text
┌────────────────────────────────────┐
│ ‹ Settings                         │
│ Appearance                         │
│ Mode        Light | Dark | Auto    │
│                                    │
│ Theme                              │
│ [■■■■■] Sage  [■■■■■] Concrete     │
│ [■■■■■] Olive [■■■■■] Terra        │
│ [■■■■■] Lav.  [■■■■■] Indigo       │
│ [■■■■■] Ice   [■■■■■] Graphite     │
│                                    │
│ Glass effects                      │
│ Off | Subtle | Enhanced            │
│                                    │
│ Reduced motion                 ◉   │
│                                    │
│ Preview                            │
│ [small body / value / CTA]         │
└────────────────────────────────────┘
```

Theme names fully legible; wrap into one column on narrow screens. Mark selection with a checkmark and label, not just color.

### Reminders (Settings)

- Custom named reminders as a calm list: large time, name, chosen weekdays, sound status and enable switch. Tap to edit.
- Time via 24-hour system time picker; weekdays individually selectable, at least one required. Sound toggle per reminder. No automatically created personal appointments or supplement recommendations.
- Separate settings for set-rest completion notifications and sound. Explain Android system permissions and potentially imprecise delivery in the background transparently.
- Existing Manrope typography, Panel, ScreenBody, system dialogs and eight themes (six originals unchanged).

## Interaction, states and performance

- Deliberate, short transitions: 120–180 ms for tap/selection feedback, 180–250 ms for screen and dialog transitions. No excessively long spring animations.
- Only meaningful microinteractions: completing a set, timer, theme switching, selecting muscle regions, saving.
- Loading states reserve the final layout space; no flickering reflow.
- Make errors actionable instead of merely reporting them; e.g. “Could not create illustration” + “Keep photo” / “Try again”.
- Empty states offer a direct next action, not generic marketing copy.
- Selected, pressed, focused, disabled, loading and error components must be distinguishable.
- Optimized asset sizes, lazy loading of larger images; no permanently compute-intensive glass effects or 3D models in all list entries.
- Respect system-wide reduced motion, larger text and high-contrast settings. Screen-reader labels for icon buttons and muscle groups; correct reading order.

## Rules against generic AI design

**Prohibited unless functionally necessary and explicitly justified:**
- Generic blue-purple gradients (no arbitrary gradients even in the Indigo theme).
- Excessive cards, badges, chips, pill buttons and decorative icons.
- Glassmorphism on every field, text element or button; glowing borders, harsh shadows.
- Random fonts, colors, spacing and radii on individual screens.
- Interchangeable stock photos, AI illustrations with inconsistent perspective, incorrect anatomy, complicated equipment.
- Copy such as “Unlock your potential”, unnecessary greetings and redundant subheadings.
- Decorative statistics, fabricated AI analysis, invented performance values or ambiguous status colors.
- Different visual systems per theme; only materials/colors change, not the information architecture.
- An exact visual copy of existing proprietary apps.

**Instead:** a clear primary action, intentional whitespace, consistent typography, a few deliberate materials, precise functional illustrations and meaningful information.

## Definition of done / design acceptance

A new UI feature is design-complete only once the applicable criteria are fulfilled.

- [ ] Manrope used throughout; local font files available.
- [ ] No unapproved UI colors outside central tokens.
- [ ] All eight themes + light/dark (16 combinations) consistent on main screens.
- [ ] System mode responds to system settings.
- [ ] Selection persists; no theme flash on restart.
- [ ] Contrast checked on actual surfaces including glass.
- [ ] Touch targets, focus, screen-reader labels, larger text and reduced motion work.
- [ ] No visible overlapping, clipping or obscured actions.
- [ ] Test at approx. 320, 360, 390 and 430 dp width and a meaningful larger view; check keyboard and safe-area states.
- [ ] Screenshots in light and dark modes; visually inspect all eight themes on main screens.
- [ ] Body recognizable as frosted glass with muscle volumes visible underneath; primary/secondary assignments professionally reviewed.
- [ ] Equipment retains recognizable, functionally correct silhouettes and consistent clay materiality.
- [ ] Theme switching tints the body/padding without touching original photos or workout data.
- [ ] App remains usable with glass effects off, without internet and without generated images (for locally available training features).
- [ ] Error, loading, empty and disabled states checked.
- [ ] No unnecessary cards, text, gradients, animations or placeholders.
- [ ] No noticeable performance degradation during training input, scrolling or timer operation; rendering as smooth as possible on target devices.
- [ ] Actual one-handed use tested; frequent actions accessible without unnecessary intermediate steps.

## UI quality rules

### Nested rounded edges — concentric corners

**MUST:** nested surfaces with spacing have geometrically harmonious radii, not automatically identical ones.

For uniform inset and circular radii:

```text
R_inner = max(0, R_outer − inset)
```

The inset is the actual distance between the relevant contours, accounting for border position. For asymmetric spacing, individual corners and continuous iOS curves, check separately; the formula is a geometric starting rule, not a universal law.

| Outer radius | Inset | Inner radius | Example |
|---:|---:|---:|---|
| 24 dp | 8 dp | 16 dp | Large panel with an inner element |
| 16 dp | 4 dp | 12 dp | Container with selection surface |
| 12 dp | 4 dp | 8 dp | Input with embedded control |

- The same radius is allowed on two independent, non-concentric components; it may be correct for flush contours.
- Pills are a special case: radius at most half the height or short side; account for actual geometry of inner pills.
- Control all radii through design tokens and shared components rather than arbitrary values per screen.
- Flutter starting point: `BorderRadius.circular(max(0.0, outerRadius - inset))`; use continuous curves where appropriate without copying the platform style.

**Acceptance:** panels, masks, thumbnails, tab selectors and buttons inside cards have visually even edge spacing.

### Border colors — translucent and adaptive

**MUST:** decorative dividers and glass borders derive from semantic theme tokens. No fixed gray borders across all eight themes.

- Light mode: neutral text/Ink color at low opacity; dark mode: lighter neutral color at moderate opacity. Glass borders may have a subtle light reflection.
- Starting values for purely decorative lines: light approx. 8–14%, dark approx. 12–20%. Check the actual composited color and adjust values as needed.
- Functional boundaries (input, focus, active selection, states) need sufficient contrast; they must not disappear into translucent lines.
- Only one meaningful visual boundary per layer. No double borders, neon outlines or outlines around every row.
- Flutter: central `borderSubtle`, `borderStrong`, `glassBorder` and `focusRing` tokens, optionally derived from Ink/Surface with alpha (`Color.withValues(alpha: ...)` on compatible Flutter versions).

**Acceptance:** check borders on matte surfaces as well as over images and glass in all 16 theme/mode combinations.

### Color — HSL is not perceptually uniform; prefer OKLCH

**MUST:** do not equalize colors based solely on HSL lightness. Identical HSL lightness values can appear differently bright (e.g. blue and yellow).

- Use **OKLCH/OKLab** for perceptual color derivations. OKLCH separates lightness (L), chroma (C) and hue (h) in a way closer to visual perception.
- The eight previously agreed base palettes in `design.md` remain unchanged. Use OKLCH for new derived steps, hover/pressed states, elevated surfaces and accent gradations, not to replace approved colors without authorization.
- Limit chroma where needed and convert into the target color space (e.g. sRGB). No uncontrolled gamut clipping.
- OKLCH lightness does **not** guarantee adequate text contrast. Recheck contrast using the actual rendered foreground/background colors.
- Treat status colors independently of the accent. Also communicate muscle intensity, charts and status through text, symbols or patterns.

**Flutter strategy:** stable precomputed semantic color values or tested color-space conversion in a central location; no unvalidated conversion per widget. Flutter does not automatically support CSS color-space syntax.

### Gradients — controlled interpolation

**SHOULD:** use gradients sparingly and only with a recognizable function. No arbitrary rainbow or generic AI gradients.

- If RGB gradients across hues tend toward a gray midpoint, test interpolation in HSL or preferably OKLCH. Select the hue path intentionally; strong intermediate colors are not always desirable.
- For multicolor gradients, consciously design lightness/chroma and compare intermediate steps on screen.
- Primary buttons, data inputs, workout lists and text surfaces are predominantly opaque.
- In Flutter, suitable intermediate colors can be precomputed and passed to `LinearGradient` as stops; do not assume the widget interpolates in OKLCH.
- For web/CSS components only: e.g. `linear-gradient(in oklch shorter hue, color1, color2)` with conventional fallback; `in hsl shorter hue` is a possible alternative.

### Typography and icons — matching optical weight

**MUST:** preserve Manrope and the agreed type scale. Match icon stroke width to the optical weight, size and purpose of neighboring text.

| Example | Font weight | Icon starting point |
|---|---:|---|
| Explanatory text, neutral lists | 400–500 | Approx. 1.5 dp on a 24-dp icon |
| Button, label, active navigation | 600 | Approx. 1.75–2 dp |
| Prominent action beside bold text | 700–800 | Approx. 2–2.25 dp, inspect optically |

These values are recommendations, not a mathematical mapping from font weight to line width. Choose the appropriate variant from icon sets with fixed weights. Do not mix arbitrary icon families. Use system-oriented iOS symbols where appropriate, subject to their licensing and platform terms.

- Center icons optically; do not blindly align to a bounding box.
- Provide icon-only buttons with understandable accessibility labels; add text when their meaning is not obvious.
- The visible icon may be small; the touch target stays large.

### Pills and icon transitions — deliberate microinteraction

**SHOULD:** animate changes in tabs, segments or timer pills smoothly, quickly and understandably.

- Clip overflowing content within the pill; optionally use a short transparent mask gradient on the sides if content slides in/out.
- Crossfade old and new icons briefly, optionally with gentle position changes; use very subtle blur only during the transition (starting value 0–2 dp).
- Do not blur the entire UI or permanent labels. No text or contrast loss in the final state.
- Duration according to the existing design.md: approx. 120–180 ms for feedback/status changes, 180–250 ms for larger transitions.
- Flutter: `AnimatedSwitcher` with stable keys, `FadeTransition`, optionally `SlideTransition`, `ClipRRect`; local `ShaderMask` or `ImageFiltered` only where justified. Selected states should be immediately apparent.
- With reduced motion: direct switching or a brief calm fade without slide/blur.

### Dark mode — depth through tonal values

**MUST:** differentiate layers in dark mode primarily through slightly lighter, graduated surfaces and, where appropriate, fine boundaries rather than black shadows.

Example structure: Background → Surface → SurfaceElevated → selected/active element. Derive values from the relevant dark theme; no blanket gray overlay layer across all themes.

- Clearly distinguish the content layer, navigation and modal layer.
- Shadows only for actual elevation; also use sparingly in light mode.
- No mandatory pure black background; no glaring pure white for all text.
- Provide opaque high-contrast alternatives for Reduced Transparency.

### Mobile viewports and Safari — 100dvh is a web rule

**MUST (web/PWA/HTML/WebView only):** avoid rigid full-screen layouts with `100vh` when mobile browser bars change dynamically.

```css
.screen {
  min-height: 100vh;  /* Fallback */
  min-height: 100dvh; /* dynamic visible viewport height */
  padding-bottom: env(safe-area-inset-bottom, 0px);
}
```

`100svh` is an alternative when a stable minimum height without resizing as browser bars change is more important. Do not blindly use `height: 100dvh` everywhere; test scrollable layouts, keyboard states and resizing.

**Native Flutter app:** no CSS viewport units. Use `SafeArea`, `LayoutBuilder`, `MediaQuery`, `viewInsets`, `Scaffold` and scrollable content. Account for system bars, Dynamic Island, Home Indicator, orientation, keyboard and available space. Bottom buttons must not be clipped when a numeric input field is open.

### White equipment photo backgrounds and blend modes

**SHOULD:** deliver equipment illustrations as cleanly isolated assets with an alpha channel. This is more reliable than blending across changing themes.

- On light surfaces, **Multiply** (`mix-blend-mode: multiply` / `BlendMode.multiply`) can visually merge pure white source material with the target color background. White pixels are neutral in Multiply mode.
- **Screen / inverse multiply** visually removes dark, not white backgrounds; “bleaching” is therefore not a reliable instruction for this purpose.
- Multiply does not produce actual isolation and also affects object colors; on dark surfaces it may render the object almost invisible. Use only as a controlled fallback on suitable light surfaces.
- Composite Flutter blend modes correctly with the actual background; a simple ColorFilter does not replace an alpha mask.
- In RepLog: preserve the original photo; separately store the neutral clay illustration or alpha-isolated asset and optional color-mask layer as described in design.md.

---

## Further binding UI standards for RepLog

| Area | Project rule |
|---|---|
| Grid | Existing 4/8/12/16/24/32/48 dp spacing; group content more tightly, separate sections clearly |
| Information hierarchy | One primary action per screen; no redundant labels, decorative numbers or badges |
| Interaction | Internal tap target at least 48 × 48 logical pixels, sufficient spacing |
| States | Define default, selected, pressed, focus, disabled, loading, empty, error and success |
| Accessibility | Text 4.5:1 normal or 3:1 large; essential UI boundaries/graphics 3:1 as internal WCAG AA targets |
| Inputs | Appropriate keyboard, decimal separator according to locale, units by value, error message at field |
| Data | Inputs immediately understandable, saving confirmed, cancel/undo for deletions, no fabricated statistics |
| Illustrations | Same glass/clay style, optionally selectable male and female model variants, start/end poses with identical muscle-ID structure |
| Muscle maps | Clear legend, primary/secondary qualitative gradation; no unsupported exact activation percentages |
| Performance | Smaller list assets, larger detail images on demand, no permanent blur per list entry |
| Offline | Core features for locally stored workouts usable without internet and image generation |

### Shared components instead of manual screen corrections

- Central tokens for color, surface, typography, spacing, radius, icon size/weight, transparency-dependent borders, elevation and motion.
- Shared components for AppButton, IconButton, Input, Card/Surface, GlassNavigation, Segment/Chip, ExerciseRow, MuscleLegend, SetEditor, RestTimer and dialogs.
- Same semantic components for all themes; platform-specific adaptation only where usability or system rules suggest it.
- No hardcoded hex values, radii, fonts and animation types scattered across many screens.

## iOS: Apple-oriented design without losing RepLog's identity

The following rules combine Apple HIG [A1–A5] with the stricter or RepLog-specific goals.

### Navigation and system behavior (APPLE HIG / RepLog MUST)

- Three primary destinations: Today (`Heute`), Training (`Training`), and Analysis (`Analyse`). A settings gear in the main app bar opens a standalone settings route; there is no profile tab. Analysis groups Overview, Calendar and Progress. See [Navigation](navigation.md) for the approved structure and state behavior.

- Reliable bottom main navigation, clear active selection, labeled main tabs and predictable back navigation; do not unnecessarily block the iOS back gesture.
- Prefer native or idiomatic iOS interactions for key system functions (permission dialogs, photo selection, sharing, date/time selection); do not force Android-specific interaction patterns.
- Adapt layout to iPhone sizes, safe areas, keyboard and larger system text. Content can scroll under glass navigation, but the last list item and CTA remain accessible.
- Separate top-level and detail navigation. Modal dialogs/sheets only for clearly bounded tasks, e.g. configuring a new set parameter or reminder.
- Only declare iPad a fully supported target platform if layout and release tests are designed accordingly; also test actually required devices and compatibility modes.

### Deliberately limit Liquid Glass (APPLE HIG / RepLog MUST)

Apple distinguishes functional navigation/controls from content in its HIG. For RepLog:

| Layer | Material |
|---|---|
| Content: exercises, sets, statistics, settings | Matte, calm theme surfaces, easy to read |
| Tab bar, selected floating controls | Measured glass with clear separation from content |
| Timer, dialog/sheet | Subtle where functional; always an opaque fallback |
| Anatomy illustrations | Frosted-glass body as an independent visual language |
| Equipment illustrations | Architectural clay, not UI glass |

- Liquid Glass is not in itself a prerequisite for publication on the App Store. It is an Apple design language that can be used deliberately.
- Do not represent a Flutter glass effect as actual native Apple Liquid Glass if it is only a visual approximation. Use native support or a stable fallback where required.
- No glass on glass, blur on every card or illegible text over changing images.
- Respect dark mode, increased contrast, reduced transparency and reduced motion; provide an accessible opaque alternative.

### Accessibility (APPLE HIG / RepLog MUST)

- Apple recommends touch targets on iOS generally at least 44 × 44 pt; RepLog retains its internal 48 × 48 logical-pixel target.
- Respect Dynamic Type or platform-specific text scaling. Manrope remains the font for app content; the layout must wrap rather than clip at large accessibility text sizes.
- VoiceOver: `Semantics` labels, selected state, meaningful reading order, understandable chart/muscle descriptions; exclude decorative elements from semantics.
- Support Reduce Motion and, where possible, Reduce Transparency/Increase Contrast; obtain native system information via suitable platform integration where needed.
- Never use colors as the sole distinguishing feature. No flickering animations.
- Haptics and sound are optional and respect system settings. Do not convey required information only via vibration/sound.
- Test with VoiceOver, large text, dark mode, increased contrast, reduced motion, keyboard and other assistive technology; declare only actually tested functionality in App Store accessibility information.

### App icon and logo

- Original RepLog logomark, recognizable at small sizes without text. Create an app icon from a square 1024 × 1024 px master; iOS masks corners itself. Use Asset Catalog or Icon Composer as appropriate. Maintain a consistent core shape in Default/Dark/Clear/Tinted [A5].
- Within the app: logo and illustration accents change immediately with the theme.
- Home screen icon: iOS manages app-icon variants through the system. For explicit selection among RepLog themes, provide preconfigured alternate icons and switch at the user's request through the supported iOS API (`setAlternateIconName`, check support first) [A6]. Provide assets in advance; do not generate arbitrary images at runtime.
- The in-app change must not depend on whether the system could change the home screen icon. Respect platform dialogs and error cases; no hidden tricks.
- Static launch screen matching the app, fast startup; do not use it as additional advertising or an unnecessary loading animation.

### Frictionless first use

- Workouts and locally stored data should remain usable without signing in as long as no inherently account-based function exists.
- Optional onboarding: choose/skip the body model (female/male or neutral alternative) and change it later. Treat as a visualization setting, not a reason to request more personal data than needed.
- Theme selection, units and reminders changeable anytime in settings.
- Request system permissions only when users enable the relevant feature, with an understandable purpose description.
- No misleading dark patterns, forced push activation, advertising or tracking. Handle denied permissions gracefully.

## Body and equipment images, and tutorial rules
See [exercise tutorials and visual language](exercises.md). Platform/store requirements: [release](release.md).

## Selection and active workout
Shared catalog view for library, plan editor and active workout: search, region chips, muscle and equipment selection, grouped lists with lazy rendering; multi-select with themed checkboxes, count in the primary action. Separate ordered list with drag handle and accessible up/down actions; completed set count visible. All exercises in the active workout freely expandable without changing plan order. Do not recreate another app's interface.

Glass overlays actual scroll content, including navigation and workout dock, with safe-area/dock padding at the end of the list. No artificial background for desktop rail. High contrast/Reduce Transparency bypasses the filter. Material sample uses the same GlassSurface. Lists, inputs, primary actions and dialogs predominantly opaque.

Eight light and eight dark variants, no renumbering. The monochrome R from Manrope ExtraBold (800) is the common shape; no accent stroke.

## UI review

### UI quality (every UI change)
- [ ] Existing design.md and this file read in full.
- [ ] Eight theme IDs and Manrope preserved.
- [ ] Nested radii geometrically plausible.
- [ ] Decorative borders adaptive; functional boundaries sufficiently contrasted.
- [ ] Colors/gradients without unintended gray cast or contrast loss.
- [ ] Icons optically match typography; same icon family and clear labels.
- [ ] Pill animations fast, cleanly clipped and without blur at rest; reduced motion considered.
- [ ] Dark mode shows layers through tonal values; glass remains readable; opaque fallback works.
- [ ] No clipped text, overlap, obscured actions, keyboard problems or unnecessary UI elements.
- [ ] Exercises/illustrations consistent, muscle assignment understandable; equipment remains recognizable. Do not indiscriminately use blend modes for white photo backgrounds.
- [ ] Touch targets, screen readers, text scaling, safe areas and relevant states tested.
- [ ] Relevant variants checked via screenshot/GOLDEN test or manual test; deviations documented.


