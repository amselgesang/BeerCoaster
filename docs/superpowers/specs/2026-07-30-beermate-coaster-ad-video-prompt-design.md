# BeerMate Coaster Ad — AI Video Prompt Design

Date: 2026-07-30  
Status: Approved  
Type: Creative brief / generation prompt (not app code)

## Purpose

Provide a ready-to-paste prompt pack for a **3–5 second**, photorealistic, advertisement-like clip for AI video generators. The spot sells BeerMate’s night-out tracking idea through a classic Bavarian **beer-coaster tally** metaphor, then closes on a **BeerMate** end card.

## Creative decisions locked

| Topic | Choice |
|---|---|
| Spot type | Product / brand ad (lifestyle metaphor, not Watch UI demo) |
| Tone | Warm pub night — friendly, social, low-key |
| Structure | Single continuous macro take, then hard cut to end card |
| Branding | End card only — white “BeerMate” wordmark; no app UI mid-shot |
| Duration | ~4 seconds total (acceptable range 3–5s) |
| Brewery mark | Stylized “vintage Munich brewery” coaster (avoid relying on exact trademarked Augustiner artwork unless using an image reference the tool supports) |

## Non-goals

- Showing Apple Watch / BeerMate UI in the live-action portion
- Multi-cut editorial (mug slam / pen tick as separate generated shots)
- Cartoon or logo-drink-out animation (separate later-releases idea)
- Music bed or VO script (add in post if needed)

## Shot timing

| Time | Action |
|------|--------|
| 0.0–0.6s | Coaster + existing ballpoint tallies |
| 0.6–2.2s | Handled Masskrug lands; foam surge + slide on misted glass |
| 2.2–3.2s | Pen draws one new tally mark |
| 3.2–4.0s | BeerMate end card |

## Main generation prompt

```text
Photorealistic 4-second advertisement, single continuous macro shot on a worn wooden pub table, warm low-key Bavarian beer-hall lighting, shallow depth of field, cinematic handheld micro-drift, 24fps film look.

Open on a round cardboard beer coaster with a vintage Munich brewery logo in the center. Around the logo: several rough black ballpoint tally marks already drawn, showing beers already delivered.

A traditional handled glass beer mug (Masskrug), half-full with golden lager and thick white foam, is firmly set down onto the coaster with a solid, realistic thud. On impact, the beer surges and bubbles; foam overflows the rim and slowly slides down the cold, misted, condensation-covered glass surface in viscous rivulets. Soft specular highlights on the wet glass; amber liquid refracting warm lamp light.

A human hand enters from the side holding a black ballpoint pen and quickly draws one more sharp tally mark next to the existing strikes on the coaster—confident, casual, one-stroke motion. No face, no phone, no smartwatch in frame.

Hard cut to a simple end card: soft out-of-focus pub bokeh background, clean white wordmark “BeerMate” centered, minimal and premium, hold for the final beat.

Style: realistic commercial food/beverage photography, natural materials, no cartoon, no CGI gloss, no text overlays during the live-action portion except the final BeerMate end card.
```

## Negative prompt (optional)

```text
cartoon, anime, 3D render, plastic glass, fake foam, text on screen during action, watermark, logo mess, extra fingers, warped hands, modern IPA can, smartphone, Apple Watch, crowded faces, neon club lighting, slow-motion syrup pour, logo morphing, unreadable brand text mid-shot
```

## Generation notes

- Prefer **one continuous generation** for the tabletop action; composite or regenerate only the end card if the tool mangled the wordmark.
- If the tool supports **image reference**, feed a real Augustiner (or house) coaster photo for logo fidelity; otherwise keep the stylized Munich brewery wording.
- Aspect ratio: default **16:9** for ads; switch to **9:16** for feed by adding `vertical 9:16 smartphone feed composition, subject centered` to the prompt opening.
- Sound (if the tool generates audio): soft mug thud + quiet pen scratch; no music required.

## Success criteria

- Coaster tallies readable before and after the new tick
- Mug impact causes believable foam overflow and slow slide on condensation
- Hand/pen anatomy looks real; single clean new mark
- Final frame clearly reads **BeerMate**
- Overall feel: warm Bavarian pub, not club / neon / CGI
