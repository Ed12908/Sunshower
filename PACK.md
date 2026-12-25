# Sunshower

An original Iris shader pack for Minecraft Java Edition, tuned on a Core Ultra 5 125H with integrated Intel Arc graphics. Photon 1.4 inspired the contrast between warm highlights, cool shade and clear coastal water. All shader code and the procedural lookup table were built for Sunshower.

## Start here

1. Keep **Sunshower.zip** zipped in the instance's `shaderpacks` folder.
2. Open **Options → Video Settings → Shader Packs**, choose **Sunshower.zip**, enable shaders and apply.
3. In **Shader Pack Settings**, start with **Arc**. Use **10–12 chunks** of render distance and **5–6 chunks** of simulation distance as a starting point on this PC. If the game runs faster than needed, cap FPS to save laptop power. Raising render distance increases the work Minecraft does even when the shadow distance stays fixed.

| Profile | Shadows | Water | Best use |
| --- | --- | --- | --- |
| Eco | No real-time shadow pass | One ripple layer and sky reflections | Lower power use or busy modpacks |
| Arc (default) | 1024², 48 blocks, hardware filtering | Two ripple layers and sky reflections | Everyday play |
| Glow | 1536², 64 blocks, four filtered samples | Three ripple layers and screen-space reflections | Scenic views and screenshots |

All profiles include animated surface geometry, rain response, depth-based transparency, first-person wading ripples, underwater light refraction, sunrise and moonlight, clouds, atmospheric haze, warm torchlight and a light for held luminous blocks. Glow adds layered clouds. The Nether and End use separate lighting without a sun shadow pass.

## Adjusting the look

- **Light & Shadows** controls shadow reach, sky fill, sun path, handheld light and warmth. Raise ambient light one step for brighter caves.
- **Water** controls wave strength and clarity. Zero wave strength stills the surface. Raise clarity to see more of the bottom. Enable shoreline reflections for trees and buildings visible on screen.
- **Sky & Wind** controls grass movement, clouds and haze. **Color** controls brightness, saturation and edge smoothing.
- For extra performance, try reducing shadow distance to 32 blocks or turning off edge smoothing. Use Eco if necessary. For smoother performance during exploration, lower render distance first.

## Scope

Water movement is visual. Two travelling waves displace surface vertices while moving slope fields add fine ripples. Wandering through shallow water generates a short-lived camera-relative ripple. Minecraft still handles flow, swimming and buoyancy. Shoreline reflections only have access to the visible image and can miss off-screen objects or thin edges. Translucent blocks, mobs and block entities are excluded from the terrain shadow pass to limit draw calls. Use OpenGL with Iris. There are no dedicated Distant Horizons or Voxy rendering passes.

## Source

The editable code lives under `shaders/lib`. The dimension folders contain small generated entry points. In the source folder, run `python3 tools/field.py` to regenerate the periodic noise and wave-slope data if needed, then `python3 tools/build.py` to generate entry points and the ZIP. Run `python3 tools/check.py` with glslangValidator installed or set `GLSLANG` to its executable path. The check matches the archive to the sources and compiles and links each preset for all three dimensions.

The local source folder also contains **Preview.html** and **gallery/** with in-game captures. They stay outside the gameplay ZIP.

## License

Sunshower is distributed under the [MIT License](LICENSE).
