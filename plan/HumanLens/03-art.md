# Art and asset pipeline

## Art direction
Premium stylized 3D storybook city, warm amber lighting, deep navy and teal UI, soft materials, expressive but natural characters. Clear silhouettes, uncluttered backgrounds, cinematic framing. Avoid exaggerated stereotypes. Reference mockups are in art/.

## Production workflow
1. Blender: build reusable modular sets, rigged adult characters, camera and lighting. Keep character identity and camera stable across a case.
2. ComfyUI: create concept art and texture variations; review continuity and rights manually.
3. H3: animate approved start/end frames into short clips; verify expressions, hand motion, timing and consistency. Use clips as scene media, not as ground-truth emotion labels.
4. ArtCraft: use available local tools for UI and supporting assets; export optimized transparent PNG/WebP and audio.
5. Flutter: integrate assets via a versioned manifest, add captions and replay controls. Test on-device.

## Asset inventory for MVP
- 1 city map, 3 locations (café, office, park)
- 4 reusable adult characters, 6 expressions each, 8 gestures each
- 12 short scenes with captions, 12 case cards, 5 skill icons
- 1 UI kit, 1 ambient loop per location, 8 interface sounds
- 12 scene thumbnails, 3 location backgrounds, 1 app icon

## Naming
`loc_cafe_day_v01.webp`, `char_ada_neutral_v01.webp`, `case_001_scene_01_v01.mp4`, `case_001_en.vtt`. Keep source files separate from optimized runtime exports. Maintain asset provenance and license records.

## Example image prompt
Stylized cinematic 3D storybook game environment, cozy contemporary café, two adult characters at a small table, one glancing toward the entrance, natural understated expressions, warm amber light, teal and navy accents, soft tactile materials, clean readable composition, portrait 9:16, no text, no watermark, no logos.

## Character sheet prompt
Full-body stylized 3D adult game character, neutral relaxed pose, front and three-quarter views on separate images, consistent clothing and proportions, soft studio lighting, plain background, no text. Produce expression and gesture variations with consistent identity.

## Video prompt
Animate the approved café scene with subtle natural motion: one character briefly glances at the door, then returns attention to their companion. Fixed camera, stable identity, restrained gestures, no dialogue or text unless separately specified. End on a natural resting pose. Review output manually.
