# RepLog — binding specification for exercise tutorials and body illustrations

Binding product and visual rules for all developers. Supplements [design](design.md).

## Product rules

- Every exercise in the standard catalog has exactly one tutorial under its stable ID, never inferred from an uncertain substring or generic exercise. Do not show an incorrect placeholder for unknown custom exercises.
- Users access the tutorial in the exercise detail view and expanded details in the active workout. Reading does not stop or change training or rest timers. Text and illustrations available offline.
- Model selection is visible on first launch after introduction: Female, Male, Neutral (also "Choose later"). Profile → Body representation allows changes at any time. Purely visual preference, not a request for sex as health data; no adjustments to load recommendations, training, progress, muscle roles or sync. Persist separately on-device.
- Mini tutorial: context-dependent preparation (follow actual equipment-specific instructions for machines), starting position, movement, controlled return or end of hold, breathing cue, common mistakes and safety limits. Learn difficult/complex techniques with qualified instruction; do not derive load/repetition targets or medical recommendations from a still image. Sports are illustrative examples, not comprehensive technique or contact-sport instructions.

## Illustration and muscle rules

- Frosted Glass Anatomy: abstract adult male, female or neutral proportions of the same joint model, faceless, no intimate details, milky translucent shell with subtle edges and diffuse reflections. Muscle volumes visually sit underneath the shell. Equipment uses matte, simplified Architectural Clay models, not glass. Use all eight theme color systems; Manrope remains the global standard font. No arbitrary colors or gradients outside design tokens.
- Two consistent key poses per exercise: start and end/turnaround position; holds may show the same position twice; sports show representative stance and movement example. Same camera, front or side view. Images tap to enlarge. Additional front/back muscle map for muscles not visible in pose.
- **Qualitative coloring, not activation measurement:** role 2 primary → strongest accent, role 1 supporting → subdued accent, role 0 unassigned → neutral material. No percentages, no claimed EMG accuracy, no arbitrary differences within a role. More specific catalog assignments take precedence (chest regions, anterior/middle/posterior deltoid, latissimus, trapezius, upper/lower back, abdominal regions, abductors/adductors). If only a broad group is specified, show it as such. Full-body activity/sport does not imply uniformly maximal activation. Actual individual recruitment depends on technique, load, movement and person. Body model never changes color ranks.
- Example: close-grip lat pulldown — visibly emphasize latissimus as primary, biceps and forearms as supporting; other regions neutral. Classification derives from catalog data, not individual measurements. Do not claim a new physiological basis. Keep counted sets and qualitative tutorial classification separate in statistics.

## Implementation and future content

- 166 standard IDs (147 strength, 16 mobility, 1 cardio, 2 sports) in `app/lib/core/tutorial_catalog.dart`. Individually written tutorials. 131 hand-defined pose pairs in `app/lib/design/tutorial_poses.dart`: suitable exercise variants may share key poses, but not incorrect equipment/instructions. `tutorial_figure.dart` renders model-dependent figures dynamically in each theme instead of storing 664 individual image files. Two body models × two positions × 166 exercises = 664 selectable representations, plus neutral. No stock illustrations inconsistent with the style.
- The initial implementation shows simplified procedural volumetric schematics; this is **not expert-validated anatomy, motion simulation or photorealistic 3D rendering**. Seek expert review of lifting/balance exercises, equipment variations and sports examples for accurate positions, equipment geometry and target muscle assignments; split pose families as needed. Users must follow actual equipment and safe instruction. Future high-quality 3D renders/masks must preserve stable IDs, camera convention, groups and material rules; never overwrite original photos.
- For catalog extensions: create ID first, add tutorial and pose assignment, update tests for full 1:1 coverage, obtain expert review of the variant. No arbitrary fallback to another movement. `tutorial_test.dart` tests ID coverage, valid pose coordinates, renderability across both profiles, qualitative roles and model persistence.
- General safety orientation (not individual expert validation of every text): [Mayo Clinic — Weight training: Do's and don'ts of proper technique](https://www.mayoclinic.org/healthy-lifestyle/fitness/in-depth/weight-training/art-20045842), [ACE Exercise Library — Seated Lat Pulldown](https://www.acefitness.org/resources/everyone/exercise-library/158/seated-lat-pulldown/), [ACSM / Exercise is Medicine — Being Active for a Better Life](https://www.acsm.org/wp-content/uploads/EIM_Being-Active-for-a-Better-Life_Flyer_English.pdf). Tutorials written in original words; no third-party illustrations copied.

## Material and asset specification

## 5. Visual language: Frosted Glass Anatomy

### 5.1 Target appearance

An anatomically plausible, neutrally designed human model resembling a finely sandblasted, milky translucent glass sculpture. The outer body contour remains clear and soft; simplified muscle volumes are visible in three dimensions beneath the shell. Face, skin texture and intimate details are abstracted; no exposed tendons, bones, organs or realistic medical specimens.

Important: muscles must not look like flat stickers on an opaque body. The glass shell should gently scatter light and remain visible over colored muscle geometry.

- Front/back view, same proportions, neutral upright stance, arms slightly out to the sides.
- Anatomically meaningful, separately maskable/recolorable muscle groups. If multiple body models are offered, use the same muscle IDs and visualization rules.
- Diffuse studio light from upper left, subtle edge reflection, no dramatic contrast.
- Transparent image or neutral background; consistent framing, no text in assets.
- Material itself neutral (whitish/mineral); color dynamically applied by theme.
- Illustration, not measured biological muscle activation.

### 5.2 Muscle states

| State | Representation | Meaning |
|---|---|---|
| Unassigned | Neutral milky volume | Not assigned as a target muscle |
| Secondary | Accent at reduced visual intensity, e.g. about 40–55% | Supporting muscle group |
| Primary | Distinct, high-contrast accent | Primary muscle group |
| Selected | Outline and selection label | Interactively selected group |

Muscle legend beside/below body: Primary / Secondary. Do not display exact percentages unless measured or justified by a qualified source. Training heatmaps use logged workload, not purported physiological activation measurements. Verify assignments with experts and make them correctable by users, particularly AI suggestions.

### 5.3 Technical strategy

- Phase 1: one neutral front/back render (WebP/PNG with alpha) plus aligned separate masks for muscle groups or multilayer illustrations. Composite masks underneath translucent glass shell.
- Phase 2+: optionally optimized GLB/glTF with separate muscle meshes/material IDs; only if actual interaction/rotation adds value.
- UI fallback without 3D runtime. Symbolic SVG muscle maps only where compactness matters more than volumetric appearance.
- Consistent semantic IDs, e.g. chest, front_deltoid, triceps, lats, quadriceps, hamstrings, glutes, calves, abdominals. Align with actual data model.
- Do not regenerate complete body images for each theme or exercise.

### 5.4 Master prompt for body illustrations

```text
Original premium architectural anatomical visualization of an abstract adult
human body, neutral standing posture, orthographic front view (or back view),
smooth translucent frosted milk-glass outer shell, internal simplified
anatomically plausible muscle volumes visible THROUGH the shell, neutral
ivory mineral glass, restrained satin edge highlights, soft diffuse studio
lighting from upper left, subtle ambient occlusion, clean sculptural forms,
faceless neutral head, non-explicit abstract body, consistent anatomy and
proportions, centered composition, transparent background if supported.
No text, no labels, no organs, no exposed bones, no blood, no skin pores,
no metallic sci-fi effects, no neon, no exaggerated bodybuilding anatomy.
Separate neutral shell and region masks required for dynamic recoloring;
if the generator cannot output layers, create and validate masks separately.
```

## 6. Visual language: Architectural Clay for fitness equipment

### 6.1 Target appearance

Each machine should resemble a small, precise architectural model. Essential function and silhouette are recognizable. Simplify details rather than inventing or functionally misrepresenting them.

| Component | Representation |
|---|---|
| Frame / housing | Matte light ceramic or white-gray clay |
| Seat / back upholstery | Theme accent, satin matte |
| Handles | Dark neutral matte material |
| Weight stack | Simplified clear geometric volumes |
| Screws, cables, mechanics | Omit unless necessary for identification |
| Edges | Small soft bevels |
| Lighting | Diffuse, upper left, soft |
| Camera | Consistent three-quarter view, slightly elevated orthographic perspective |

Suggested camera convention: 35–45° azimuth, 15–25° elevation, no extreme perspective. Centered object, about 10–15% margin and unobtrusive ground shadow. Square catalog assets (e.g. 1024 × 1024); separate larger detail view if needed. Show free-weight exercises with barbell, dumbbell, bench or minimal neutral accessories as appropriate.

### 6.2 Workflow: user's photo → illustration

1. User photographs the actual equipment (or selects their own photo).
2. Preserve original photo separately; allow cropping, rotation and machine region correction if needed.
3. AI proposes equipment type, name and reduced illustration; the photo is a geometric reference, not an arbitrary replacement machine.
4. Remove unnecessary details, preserve seat, handles, motion axes and characteristic silhouette.
5. User reviews preview and can correct, approve, regenerate or keep photo.
6. Generate and cache neutral render and validated upholstery/accent mask.
7. App recolors upholstery dynamically using active theme. Image generation must never overwrite existing training data or original photos.

Ask for clarification or use a neutral representation when equipment type is unclear; never infer supposedly safe instructions from a misidentified machine. Without AI/internet, exercise can be created with original photo or neutral placeholder. Generation optional and asynchronous; require informed approval for upload/storage by external AI.

### 6.3 Master prompt for equipment illustrations

```text
Original architectural clay render of the specific gym exercise machine
shown in the reference photo. Preserve the recognizable silhouette and
functional geometry: frame, seat, backrest, handles, pivots and relevant
weight system. Simplify nonessential fasteners, branding and minor details.
Matte ivory-white ceramic frame, neutral mid-gray satin upholstery as a
recolorable region, dark matte handles, subtle bevels, clean industrial
product model, orthographic three-quarter view from slightly above,
soft diffuse studio light from upper left, restrained ambient occlusion,
centered object with generous padding, isolated transparent background
if supported, square aspect ratio. No text, logo, people, gym interior,
neon, shiny chrome, exaggerated glass or invented major parts.
Provide a neutral base and separate aligned upholstery mask if possible;
otherwise validate a separately created mask before use.
```

### 6.4 Asset requirements

- Consistent format, lighting, scale, margins, shadow, silhouette and materials across exercises.
- Proposal: separate original, neutral render, mask and metadata; alternate text description for accessibility.
- Small images for lists, higher-quality assets for details; caching and appropriate compression.
- Masks must align precisely. Coloring must not spill beyond outlines or impair material depth/shadows.
- Never invent brand logos in AI assets. Privacy: do not send original photos to external services without informed choice.
