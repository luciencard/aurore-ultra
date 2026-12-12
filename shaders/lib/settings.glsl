// Aurore Ultra - settings (changed from the shader options screen)

// shadows
#define SHADOW_SOFTNESS 1.0 // [0.25 0.5 1.0 1.5 2.0 3.0]
#define SHADOW_SAMPLES 32 // [8 16 24 32 48 64]
#define COLORED_SHADOWS
const int shadowMapResolution = 4096; // [1024 2048 3072 4096 6144 8192]
const float shadowDistance = 192.0; // [96.0 128.0 160.0 192.0 256.0 320.0]
const float shadowDistanceRenderMul = 1.0;
const float sunPathRotation = -30.0; // [-45.0 -40.0 -35.0 -30.0 -25.0 -20.0 -10.0 0.0]
const bool shadowHardwareFiltering0 = true;
const bool shadowHardwareFiltering1 = false;
const float ambientOcclusionLevel = 0.6;

// light
#define SSAO_SAMPLES 12 // [0 6 8 12 16 24 32]
#define HAND_LIGHT
#define LAVA_BRIGHTNESS 1.0 // [0.5 0.75 1.0 1.5 2.0]
#define SUN_STRENGTH 1.0 // [0.5 0.75 1.0 1.25 1.5 2.0]

// sky
#define VOLUMETRIC_CLOUDS
#define CLOUD_STEPS 48 // [16 24 32 48 64 96 128]
#define CLOUD_LIGHT_STEPS 6 // [2 3 4 6 8 10]
#define CLOUD_COVERAGE 0.45 // [0.2 0.3 0.4 0.45 0.5 0.6 0.7 0.8]
#define CLOUD_SHADOWS
#define AURORA
#define STARS

// atmosphere
#define VOLUMETRIC_LIGHT
#define VL_STEPS 24 // [8 12 16 24 32 48 64]
#define VL_DENSITY 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define FOG_DENSITY 1.0 // [0.0 0.5 1.0 1.5 2.0 3.0]

// water and reflections
#define SSR_STEPS 32 // [12 16 24 32 48 64]
#define WATER_WAVES 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
#define WATER_CAUSTICS
#define WET_SURFACES

// wind
#define WAVING_FOLIAGE
#define WIND_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0 3.0]

// camera
#define EXPOSURE 1.0 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.4 1.6 2.0]
#define BLOOM_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
#define SATURATION 1.0 // [0.7 0.8 0.9 1.0 1.1 1.2 1.3]
#define VIGNETTE
