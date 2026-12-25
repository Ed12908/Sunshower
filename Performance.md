# Sunshower performance on Intel Arc integrated graphics

**Use Arc first.** It keeps the dynamic shadows and water effects, with less work per pixel than Glow. Consider capping FPS in Video Settings once you choose a preset. An uncapped game can consume the extra GPU capacity even with a lighter pack.

| Pack and preset | Coast, average FPS | Forest, average FPS |
| --- | ---: | ---: |
| Sunshower Eco | 239 | 179 |
| Sunshower Arc | 182–212 | 170–174 |
| Sunshower Glow | 130 | 162 |
| Photon 1.4 Low | 44 | 35 |
| Photon 1.4 High | 32 | 36 |

These are short local measurements, rounded to the nearest frame per second. Arc shows the range of three run averages. Each other row is a single run. The results reflect these scenes and this machine. They do not predict frame rates in large modpacks, on servers, during chunk generation, or with VSync enabled.

## How the comparison was run

- Intel Core Ultra 5 125H, Intel Arc integrated graphics (Meteor Lake), Mesa 26.2.6 OpenGL on Linux.
- Minecraft Java 1.21.1, Fabric Loader 0.20.1, Iris 1.8.8, Sodium 0.6.9, Fabric API and a temporary test client mod. The test used only those mods.
- 2560 × 1440 game framebuffer, hidden window, VSync off, uncapped, 10 chunks rendered and 5 simulated. Seed 86, daytime 3000, clear skies, spectator camera. The wooden pier was built in this temporary world.
- The coastline camera faced down the beach from (-88.5, 68, 53.5), yaw 155°, pitch 9°. The forest camera faced the trees from (-115.5, 69, 40.5), yaw 75°, pitch 15°.
- After loading each view, the test client counted world-render starts over elapsed wall time for about eight seconds. The final Arc check used seven seconds. Captures were requested just before the counting windows. Arc recorded 212, 184 and 182 FPS at the beach, and 172, 174 and 170 FPS in the forest. The last build added the Glow cloud option, which is off in Arc and Eco.
- Each pack ran at its own preset defaults, so the effects differ. Photon includes more expensive atmospheric and lighting effects. Sunshower uses precomputed cloud noise, forward lighting, short-range terrain shadows and a single color pass in Arc. Glow adds a scene copy for shoreline reflections.

See [the raw frame counts and timings](Benchmarks.csv). To compare the original 2560 × 1440 captures, open `Preview.html` locally after cloning or extracting the repository.
