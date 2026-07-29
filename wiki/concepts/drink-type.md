---
title: Drink type
type: concept
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Drink type

A reusable catalog entry describing a drink the user can log.

## Fields (v1 intent)

| Field | Meaning |
|---|---|
| Name | Display label (e.g. “Pilsner”, “House wine”) |
| ABV % | Alcohol by volume |
| Volume | Serving size (prefer ml as canonical unit) |
| Photo | Optional image managed on iPhone |

## Where managed

- Create / edit / delete on **[iPhone](../platforms/iphone-app.md)**
- Select / log on **[Watch](../platforms/watch-app.md)** during a [session](session.md)

## Derived quantity

Pure alcohol mass uses [alcohol math](../systems/alcohol-math.md): volume × ABV × density of ethanol.

> Open question: Default presets shipped with the app?
> Open question: Canonical volume unit in UI (ml vs oz) vs storage?
