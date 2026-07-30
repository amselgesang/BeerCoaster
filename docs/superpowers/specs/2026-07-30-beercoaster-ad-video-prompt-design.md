

# BeerCoaster Coaster Ad — AI Video Prompt Design

Date: 2026-07-30  
Status: Approved  
Type: Creative brief / generation prompt (not app code)

## Purpose

Provide a ready-to-paste prompt pack for a **7-second**, photorealistic, advertisement-like clip for AI video generators. The spot sells BeerCoaster’s night-out tracking idea through a classic Bavarian **beer-coaster tally** metaphor, then closes on a **BeerCoaster** end card / logo beat.

**Stability rule:** never generate video first. Generate and **finalize a still storyboard** (key-frame images), then drive video from those locked frames.

## Tally mark canon (must stay consistent everywhere)

Classic pub **group-of-five** on the coaster’s right perimeter:


| Moment            | Marks                                                                                                                                                  |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Open / before pen | Exactly **four parallel vertical** black ballpoint strokes. **Not yet crossed.** No fifth mark of any kind.                                            |
| After mug lands   | Hand draws the **fifth** stroke: one continuous **horizontal crossing pull** that gates **through all four** verticals (the classic “bundle of five”). |


Do **not** describe the fifth mark as a separate tick beside the group, a fifth vertical, or a stroke that avoids the four. The only “uncrossed” rule is the **opening state**.

## Creative decisions locked


| Topic           | Choice                                                                                                                                                           |
| --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Spot type       | Product / brand ad (lifestyle metaphor, not Watch UI demo)                                                                                                       |
| Tone            | Warm pub night — friendly, social, low-key                                                                                                                       |
| Structure       | Single continuous macro take, then hard cut to end card / logo                                                                                                   |
| Branding        | End card / logo beat — BeerCoaster **logo character** (app-icon man with Masskrug in the wooden/gold barrel ring) appears with the “BeerCoaster” wordmark; he **speaks** the tagline **“Prost! To great times!”** (lip-sync + voice). May start as soon as the logo scene begins. No app UI mid-shot |
| Duration        | **7 seconds** total                                                                                                                                              |
| Coaster texture | Match the attached reference photo exactly (matte white cardboard, deep royal-blue vintage Munich brewery print)                                                 |
| Brewery mark    | Use image reference: `raw/assets/nice-france-may-augustiner-brau-munchen-beer-coaster-blue-vintage-brewery-logo-traditional-bavarian-design-round-449415158.jpg` |
| Ratios          | Preserve the coaster’s printed blue ring as the mug footprint / diameter guide — the Masskrug base sits within that ring                                         |
| Tallies          | See **Tally mark canon** above — four uncrossed verticals at open; fifth is the horizontal crossing pull after mug impact                                        |
| Generation order | **Storyboard stills first → human finalize → video only from locked frames.** No direct text-to-video skip of this gate.                                         |



## Non-goals

- Showing Apple Watch / BeerCoaster UI in the live-action portion
- Multi-cut editorial (mug slam / pen tick as separate generated shots)
- Cartoon or logo-drink-out animation (separate later-releases idea)
- Music bed or VO script (add in post if needed)
- Opening already showing a crossed/gated group of five
- Drawing a fifth **vertical** instead of the crossing horizontal
- Drawing a fifth mark **beside** the four without crossing them



## Shot timing (7s)


| Time     | Action                                                                                                  |
| -------- | ------------------------------------------------------------------------------------------------------- |
| 0.0–0.8s | Coaster fill: reference texture + **four uncrossed vertical** tallies on the right perimeter (readable) |
| 0.8–2.6s | Handled Masskrug lands on the coaster within the blue ring; foam surge + slide on misted glass          |
| 2.6–4.2s | Pen draws the **fifth** mark: one **horizontal crossing pull** through all four verticals               |
| 4.2–4.6s | Brief beat — group of five now complete; **keep short**; do not linger on a static tabletop hold        |
| 4.6–7.0s | BeerCoaster logo / end card — logo character on screen; he **says** **“Prost! To great times!”** (~2.4s) |




## Image reference (required)

Feed the generator this file as the coaster texture / artwork reference:

`raw/assets/nice-france-may-augustiner-brau-munchen-beer-coaster-blue-vintage-brewery-logo-traditional-bavarian-design-round-449415158.jpg`

Preserve from the reference:

- Thick matte white cardboard, non-reflective surface
- Deep royal-blue print on white (central serrated square + crozier mark, “J. W.”, Fraktur brewery name, hop vines, thick outer blue ring + thin inner ring)
- Correct circular proportions; the thick blue outer ring sits close to the edge and defines the mug landing diameter

**Additive only (not in the photo):**

1. At open: four rough **black** ballpoint **vertical** tallies on the visible right-side perimeter, inside the ring — **uncrossed**.
2. On camera after mug impact: the **fifth** stroke — one **horizontal crossing pull** through those four.



## Generation process (required)

Do **not** run text-to-video until Phase A is approved. Direct video from the long prompt alone is too unstable for tally geometry, mug/ring scale, and coaster texture.

```text
Phase A — Storyboard stills  →  human review / regenerate  →  lock frames
Phase B — Video from locked storyboard only
```

### Phase A — Key-frame storyboard (images first)

Generate **five still key frames** as separate images (or one labeled contact sheet). Attach the coaster reference photo to every frame that shows the coaster. Keep camera, lighting, wood table, coaster print, and mug scale **identical** across KF1–KF4; only action state changes.

| ID | ~Time | Still must show |
|----|-------|-----------------|
| **KF1** | 0.0s | Coaster only (or mug not yet landed). Reference texture. **Four uncrossed vertical** black tallies on right perimeter. No fifth mark. Blue ring readable as mug-diameter guide. |
| **KF2** | ~2.0s | Masskrug **down** inside the blue ring; foam surge / overflow starting; condensation on glass. Tallies still **four uncrossed verticals** (pen not yet drawing). |
| **KF3** | ~3.4s | Hand + black ballpoint mid-stroke: **horizontal crossing pull in progress** through the four verticals (or just completed). Mug still on coaster. |
| **KF4** | ~4.4s | Short beat: mug on coaster, **completed group of five** (four verticals + one horizontal cross). No logo yet. |
| **KF5** | ~5.5–7.0s | End card: BeerCoaster **logo character** (match app icon) centered — smiling man with Masskrug in wooden/gold riveted ring — plus “BeerCoaster” wordmark. Still implies he is about to speak / mid-toast; tagline is **spoken in Phase B**, not only printed. |

**Gate:** regenerate any failing frame before moving on. Do not “fix it in video.” Lock only when all of the following pass:

- Coaster texture matches the reference (matte white + royal-blue print)
- Mug base fits the printed blue ring (not oversized / undersized)
- KF1–KF2: exactly four verticals, uncrossed
- KF3–KF4: fifth mark is the horizontal cross through all four
- KF5: BeerCoaster logo character matches app icon; “BeerCoaster” wordmark readable
- Continuity: same table, light, coaster artwork, mug look across KF1–KF4
- Tagline delivery is validated in Phase B audio (character speaks it)

### Phase A — Shared still style (prepend to every key-frame prompt)

```text
Photorealistic still, commercial food/beverage photography, worn wooden pub table, warm low-key Bavarian beer-hall lighting, shallow depth of field, 24fps film look, natural materials, no cartoon, no CGI gloss.
IMAGE REFERENCE (required when coaster is visible): match the attached Augustiner-style beer coaster photo 1:1 for matte cardboard texture, deep royal-blue vintage Munich print, hop vines, and ring geometry. The thick blue outer ring defines the mug landing diameter.
```

### Phase A — Per-frame prompts

**KF1 — Open / four uncrossed**

```text
[Shared still style]

Macro top-three-quarter view of the round coaster filling the frame on the wooden table. No mug on the coaster yet (or mug only approaching, not touching). On the visible right-side perimeter inside the blue ring: exactly four rough black ballpoint vertical tally marks, parallel, unfinished pub tally — NOT crossed, no fifth mark. Coaster print and ring geometry match the reference.
```

**KF2 — Mug down, tallies still four**

```text
[Shared still style]

Same camera and coaster as KF1. A traditional handled Masskrug, half-full golden lager with thick white foam, firmly seated centered within the coaster’s blue ring. Foam overflowing; cold misted glass with condensation; amber liquid under warm lamps. Right-perimeter tallies still show exactly four uncrossed vertical black strokes — pen not in frame yet.
```

**KF3 — Crossing fifth pull**

```text
[Shared still style]

Same camera, coaster, and mug as KF2. A human hand (no face, no phone, no watch) holds a black ballpoint pen and draws the fifth tally: one horizontal crossing stroke gating through all four verticals. Show mid-pull or just-finished cross — must intersect all four; not a fifth vertical; not a separate tick beside the group.
```

**KF4 — Bundle complete, pre-logo**

```text
[Shared still style]

Same setup as KF3. Hand may be exiting or gone. Tallies show the completed classic group-of-five: four verticals crossed by one horizontal. Mug still on coaster within the blue ring. Brief calm beat — no BeerCoaster text yet.
```

**KF5 — BeerCoaster logo character (end card)**

```text
Brand end-card still matching the BeerCoaster app icon character: a friendly smiling man with dark wavy hair and short beard, navy blue henley, holding a dimpled Masskrug of golden lager with white foam in a toast pose, framed in a circular dark-wood barrel opening with a bright gold/brass riveted outer ring, on a soft out-of-focus Bavarian pub bokeh or deep dark background. Clean white wordmark “BeerCoaster” near the logo. Character mouth slightly open / mid-toast expression ready to speak. Match Design/AppIcons logo character 1:1 — do not invent a different mascot. No coaster live-action, no mug slam scene, no extra UI.
IMAGE REFERENCE (required): attach the BeerCoaster app icon (e.g. Design/AppIcons/watch/AppIcon-1024.png) for character and ring fidelity.
```

### Phase B — Video only after storyboard is locked

Use the **finalized KF1–KF5 images** as the primary conditioning (image-to-video, keyframe interpolation, first/last frame, or multi-reference — whatever the tool supports). Do **not** regenerate the story from text alone.

Prefer one of these tool modes (in order):

1. **Multi-keyframe / storyboard-to-video** with KF1→KF2→KF3→KF4 then hard cut to KF5
2. **First + last (+ mid) frames**: KF1 start, KF2/KF3 guides, KF4 end of live-action; KF5 as separate end-card hold or hard cut
3. If only single image-to-video: generate live-action from KF1→KF4 chain in segments, then cut to KF5 — still never skip Phase A

### Phase B — Video prompt (use with locked frames)

```text
Photorealistic 7-second advertisement animated STRICTLY from the locked storyboard key frames provided (KF1–KF5). Do not invent a different coaster print, tally layout, mug scale, or camera setup.

Single continuous macro live-action from KF1 through KF4 on a worn wooden pub table, warm low-key Bavarian beer-hall lighting, shallow depth of field, cinematic handheld micro-drift, 24fps film look. Preserve coaster texture and blue-ring mug diameter from the storyboard and the attached coaster reference.

Motion timeline:
0.0–0.8s — hold/settle on KF1: coaster with exactly four uncrossed vertical black tallies on the right perimeter.
0.8–2.6s — interpolate to KF2: Masskrug lands inside the blue ring with a solid thud; beer surges; foam overflows and slides down misted condensation-covered glass.
2.6–4.2s — interpolate to KF3: hand with black ballpoint draws one horizontal crossing pull through all four verticals (classic group-of-five).
4.2–4.6s — brief settle on KF4: completed crossed tally, mug on coaster; keep this hold very short.
4.6–7.0s — hard cut to KF5: BeerCoaster logo character animation. The logo character (app-icon man with the Masskrug in the wooden/gold ring) animates naturally — subtle toast motion, friendly face, clear lip-sync — and **speaks aloud** the exact line: “Prost! To great times!” Warm, cheerful, pub-friendly male voice matching the character. “BeerCoaster” wordmark visible. Optional light text caption of the same line is fine only if it does not replace the spoken delivery. Hold to 7.0s.

No face/phone/smartwatch in the live-action coaster portion. During the logo beat, only the BeerCoaster logo character speaks the tagline. Natural materials for the tabletop; logo beat may match the illustrated brand character. No CGI gloss on the beer-foam live-action.
```



## Negative prompt (optional)

Use for both stills and video:

```text
cartoon, anime, 3D render, plastic glass, fake foam, text on screen during action, watermark, logo mess, extra fingers, warped hands, modern IPA can, smartphone, Apple Watch, crowded faces, neon club lighting, slow-motion syrup pour, logo morphing, unreadable brand text mid-shot, wrong coaster artwork, glossy laminated coaster, mug larger than coaster ring, mug smaller than coaster ring, already crossed tally group at open, five tallies already present before pen, fifth vertical tally, separate fifth tick beside the four without crossing, missing crossing stroke, long static hold after mug down before logo, ignoring storyboard key frames, changing coaster design between frames, wrong logo character, different mascot, silent end card, tagline only as text with no speech, misspelled spoken line, missing “Prost! To great times!”, wrong end-card slogan, mute logo character
```



## Generation notes

- **Always Phase A before Phase B.** If video drifts, regenerate the weak key frame, re-lock, then re-run video — do not only re-roll video from text.
- **Always attach** the coaster reference image to every coaster-visible still and to the video job.
- Feed **locked KF images** into the video tool as storyboard / keyframes / first-last frames.
- Prefer continuous live-action KF1→KF4; hard-cut or composite KF5 if the tool mangled the logo character, wordmark, or spoken line.
- End-card: attach **BeerCoaster app icon** as character reference; tagline must be **spoken by the logo character**: **“Prost! To great times!”** (exact wording). Text-only tagline is not enough.
- Enable audio generation for Phase B (or ADR VO in post lip-synced to the character) if the video tool’s speech is weak.
- Aspect ratio: default **16:9** for ads; switch to **9:16** for feed by adding `vertical 9:16 smartphone feed composition, subject centered` to still and video prompts.
- Sound: soft mug thud + quiet pen scratch in live-action; logo beat = character VO of the tagline; no music required unless added in post.
- Timing priority: compress the post-mug / pre-logo pause; spend the time on impact, the **crossing fifth pull**, and the speaking logo beat within **7s**.
- If the model keeps drawing an uncrossed fifth: fix **KF3/KF4 stills** first (“gates through all four verticals” / “completes the bundle of five”), then re-animate.



## Success criteria

### Storyboard (Phase A) — must pass before video

- KF1–KF4 share continuous look; coaster matches reference texture/print
- Mug base sits correctly inside the blue ring in KF2–KF4
- KF1–KF2: exactly **four vertical** black tallies, **uncrossed**
- KF3–KF4: fifth mark is one **horizontal crossing pull** through all four
- KF5 shows the **BeerCoaster logo character** (matches app icon) + readable **BeerCoaster** wordmark

### Final video (Phase B)

- Full spot reads as **~7 seconds**, not a long tabletop hold into a brief logo
- Logo character **speaks** **“Prost! To great times!”** with clear audible delivery (lip-sync preferred)
- Motion respects locked storyboard (no reinvented tallies, mug scale, or coaster art)
- Overall feel: warm Bavarian pub, not club / neon / CGI

