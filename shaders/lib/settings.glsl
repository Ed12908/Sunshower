#define SUN_SHADOWS
#define SHADOW_TAPS 1 // [1 4]
const int shadowMapResolution = 1024; // [512 768 1024 1536 2048]
const float shadowDistance = 48.0; // [24.0 32.0 48.0 64.0 80.0 96.0]
const float sunPathRotation = -28.0; // [-40.0 -28.0 -15.0 0.0 15.0 28.0 40.0]
const float shadowDistanceRenderMul = 1.0;
const bool shadowHardwareFiltering = true;
#define SOFT_CLOUDS
//#define CLOUD_DEPTH
#define WAVE_HEIGHT 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define WATER_DETAIL 2 // [1 2 3]
#define WATER_CLARITY 1.0 // [0.6 0.8 1.0 1.2 1.5 2.0]
//#define SHORE_REFLECTIONS
#define WIND
#define SOFT_EDGES
#define WADING
#define HAND_LIGHT
#define TORCH_WARMTH 1.0 // [0.0 0.5 0.75 1.0 1.25]
#define SHADE_LIFT 1.0 // [0.7 0.85 1.0 1.15 1.3 1.5]
#define HAZE 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define EXPOSURE 1.0 // [0.7 0.8 0.9 1.0 1.1 1.2 1.3]
#define COLOR 1.0 // [0.75 0.85 0.95 1.0 1.05 1.1 1.2]
#ifdef OVERWORLD
    #ifdef SUN_SHADOWS
        #define CAST_SHADOWS
    #endif
#endif
