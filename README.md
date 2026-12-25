# Sunshower

Sunshower is a **performance shader pack** for Minecraft Java Edition and [Iris](https://www.irisshaders.dev/), tuned for Intel Arc integrated graphics. Choose from three presets to balance frame rate with dynamic shadows, animated water and atmospheric lighting.

**[Download Sunshower.zip](https://github.com/Ed12908/Sunshower/raw/refs/heads/main/Sunshower.zip)** · [Screenshots](gallery/) · [Performance tests](Performance.md) · [Settings guide](PACK.md)

![Sunrise over a wooden pier with ripples reflecting the sun, captured with Glow](gallery/pier.png)

## Install

1. Launch Minecraft Java Edition with Iris and the OpenGL graphics backend.
2. Open **Options → Video Settings → Shader Packs → Open Shader Pack Folder**.
3. Put **Sunshower.zip** in that folder. Keep it zipped.
4. Select **Sunshower.zip**, enable shaders and click **Apply**. Start with **Arc** in **Shader Pack Settings**.

Use the small pack download above for gameplay. GitHub’s source archive also contains the full-resolution comparison gallery and development tools.

## Choose a preset

| Preset | Shadows | Water and sky |
| --- | --- | --- |
| **Eco** | Uses Minecraft’s ambient occlusion without a shadow map | One ripple layer, sky reflections and drifting clouds |
| **Arc** · default | 1024² map, 48 blocks, hardware filtering | Two ripple layers, sky reflections and edge smoothing |
| **Glow** | 1536² map, 64 blocks, four filtered samples | Three ripple layers, shoreline reflections and layered clouds |

On integrated graphics, try a 10–12 chunk render distance first. For a little more performance while keeping dynamic shadows, lower **Light & Shadows → Shadow distance** to 32 blocks.

| Arc · forest shade | Arc · underwater |
| --- | --- |
| ![Tree shadows on a grassy slope](gallery/arc-trees.png) | ![Sunlight refracted through the waves](gallery/dive.png) |
| **Arc · coastline** | **Glow · moonrise** |
| ![Blue water, sandy coast and a forest](gallery/arc-beach.png) | ![A lantern illuminating a wooden pier under the moon](gallery/moon.png) |

To compare all three presets with Photon 1.4, download or clone the source and open `Preview.html` locally with the `gallery` folder beside it.

## Compatibility and limits

| Minecraft Java | Iris | Tested |
| --- | --- | --- |
| 1.21.1 | 1.8.8 | All presets in the Overworld, plus Nether and End rendering |
| 1.21.11 | 1.10.8 | Arc in the Overworld |
| 26.2 | 1.11.4 | Arc in the Overworld |

These tests used Fabric, Sodium and OpenGL. The pack has no dedicated Distant Horizons or Voxy passes. Waves and wading ripples are visual effects. Minecraft still controls water flow and swimming. Glow can reflect only objects visible on screen.

## Performance

In two fixed views at 2560 × 1440 on an Intel Core Ultra 5 125H, Arc averaged **182–212 FPS on the coast** and **170–174 FPS in the forest** across three short runs. The test used a hidden game window, 10 chunks of render distance, VSync off and a minimal mod setup. Other hardware, modpacks and world generation can change the results considerably. See the [test method](Performance.md) and [raw timings](Benchmarks.csv).

## Build and check

The editable GLSL lives in [shaders/lib](shaders/lib). The build generates the dimension entry points and packages the shader files together with [the in-pack guide](PACK.md). It uses Python 3 and the standard library.

```sh
python3 tools/build.py
python3 tools/check.py
```

The second command checks the archive and links every preset and dimension with `glslangValidator`. If the validator is outside your PATH, set the `GLSLANG` environment variable to its executable path. Run `python3 tools/field.py` only when regenerating the periodic noise and water slope texture.

## Credits

Photon Shaders 1.4 inspired the warm highlights, cool shade and coastal water. Sunshower uses original GLSL and a procedurally generated lookup texture. The gallery shows in-game captures from the same test world.

## License

Sunshower is distributed under the [MIT License](LICENSE).
