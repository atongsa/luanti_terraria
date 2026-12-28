# Art Direction — Luanti Terraria Inspired

**Goal**: Establish a clear, original visual language so future texture work is consistent, readable in 3D voxel space, and free of any proprietary references.

All art must be original. Do not copy, trace, or closely imitate assets from Terraria or any other commercial game.

## Style Guidelines

- **Resolution**: 16×16 PNG (Luanti default). Keep important features readable at that size.
- **Style**: Clean pixel art with limited per-texture palettes (typically 4–8 colors). Prefer flat colors with simple shading rather than gradients or noise.
- **Voxel readability**: Designs should still read clearly when applied to cubes or simple models. Avoid ultra-fine detail that disappears at distance.
- **Consistency**: Related objects (ores in stone, painted planks, armor pieces) should share base colors and shading approach.
- **Lighting**: Assume standard Luanti lighting. Avoid relying on baked shadows that break when the node is rotated or the light changes.
- **Transparency**: Use only where needed (water, clearpane, foliage). Prefer opaque where possible for performance.

## Color Palettes (suggested starting points)

### Surface
- **Forest**: Turf greens (#3a7a3a, #2e5e2e), soil browns (#6b4423, #4a2e16), timber (#8b5a2b).
- **Desert**: Sand tans (#c2a36b, #a88b4e), warmer stone.
- **Snow**: Clean whites (#e8e8f0) with cool blue-gray shadows.

### Underground / Caves
- **Cragstone**: Mid grays (#6e6e6e, #4a4a4a) with slight cool tint.
- **Decorations**: Dampmoss (dark green-gray), glintcrystal (bright cyan-white with soft glow suggestion), cavevine (deep green).

### Underworld
- **Ashrock**: Dark gray with reddish undertones (#3a2a28).
- **Moltenflow**: Bright oranges/reds (#ff6a00, #cc3300) with darker crust edges.
- **Ashbrick**: Darker brick pattern on ashrock base.

### Hardmode
- **Cobaline**: Cool blue-gray ore highlights.
- **Mythral**: Greenish metallic highlights.
- **Adamantine**: Warm red-metallic highlights.

### Entities (concept colors)
- **Gelblob**: Translucent bright green (#4caf50 range) with lighter highlights.
- **Gloombat**: Dark gray-blue with small wing suggestion.
- **Duskwalker**: Tall, desaturated gray-brown.
- **Ripplemaw**: Deep teal / dark blue with lighter underbelly suggestion.
- **CragCrawler**: Low, rocky gray with stone-like texture.
- **Gloomseer**: Large floating form; phase 1 muted gray, phase 2 vivid green.
- **Embermaw**: Dark stone with molten orange cracks.
- **Cogmaw**: Metallic gray with bronze/copper accents.

### NPCs
- **Wayseer**: Tall humanoid, warm timber-brown clothing with a simple cloak or hood suggestion.
- **Barterwight**: Slightly shorter, muted greens/browns, merchant-style satchel suggestion.
- **Hearthward**: Builder look — timber and stone tones, tool belt suggestion.

## Priority Texture List (recommended order)

1. Core nodes: turf, soil, cragstone, timber, foliage, sand, snow, water.
2. Ores (early + hardmode) and underworld (ashrock, moltenflow).
3. Building blocks: timberplank (+ painted variants), cragbrick, ashbrick, sandbrick, clearpane.
4. Key early enemies: gelblob, gloombat, duskwalker, ripplemaw, cragcrawler.
5. NPCs: wayseer, barterwight, hearthward.
6. Important items: tools (cragpick, timberaxe, shortblade), hide armor set, timberrod, potions.
7. Bosses and projectiles.
8. Decorations and furniture.

## Entity Concept Notes (original designs only)

- **Gelblob**: Simple hopping gelatinous cube/blob. Soft edges, bright green, slight transparency. Death: shrink + particle burst.
- **Gloombat**: Small flying cave creature. Flat-ish body, dark, simple wing shapes when seen from the side.
- **Duskwalker**: Tall, slow night walker. Roughly humanoid silhouette but clearly non-human (elongated limbs or hunched posture).
- **Ripplemaw**: Low, wide swimming predator. Dark teal, low profile so it reads as aquatic.
- **CragCrawler**: Slow, tough cave crawler. Low to the ground, rocky texture that blends with cragstone.
- **Gloomseer**: Large floating eye-like or orb-like form with phase color shifts. Original silhouette — avoid direct eye-with-teeth designs.
- **Embermaw**: Wide, advancing underworld threat with molten accents.
- **Cogmaw**: Mechanical multi-phase form with clear gear/cog motifs in an original arrangement.

## Practical Notes for Artists

- Export as indexed or limited-color PNG when possible.
- Test in-game on both bright surface and dark cave lighting.
- Name files exactly as listed in the per-mod texture READMEs.
- Place node textures in `mods/nodes/textures/`, entity textures in `mods/entities/textures/`, item textures in `mods/items/textures/`.
- Update the corresponding README when a real texture replaces a placeholder.

## Current Status (Day 41)

Most in-game visuals are still solid-color or reused placeholders. This document is the reference for the next art pass. See also the individual texture READMEs for exact required filenames.
