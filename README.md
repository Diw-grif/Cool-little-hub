# Boll UI Gen 3 — v6.2.0 Stage 10 RC2

## Included
- Original Boll UI splash artwork default asset: `rbxassetid://94723890247502`.
- Rebuilt progress track and percentage overlay in the artwork's progress-bar area.
- Eased progress animation, ambient cyan/violet dust, and particle dissolve at 100%.
- Splash can be disabled with `Splash = false` in `CreateWindow({...})`.
- Duration can be changed with `SplashDuration = 3.6`.
- Optional split Santa-hat layer is supported through `SplashImage`, `SplashHatImage`, and `SplashHatLayerReady`.

## Santa hat layer status
The supplied asset is a single flattened image. To animate the hat independently without leaving a static duplicate behind, the background plate and transparent hat overlay must be uploaded as separate Roblox image assets. The optional split-layer code is present, but must not be enabled until those two asset IDs are supplied and the clean plate has been visually checked.

## Motion and interaction
The existing tab transition and control implementations are retained. The splash is layered over the created window and the main root is shown only after the splash completes. The animation uses Roblox TweenService and standard GUI instances.

## Validation status
Archive integrity and source-file consistency can be checked locally. No Luau parser, Roblox Studio session, or target runtime session was available here, so this is a Release Candidate and is not represented as runtime-tested.
