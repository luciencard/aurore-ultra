// Aurore Ultra - math helpers, noise, packing
#define PI 3.14159265
#define saturate(x) clamp(x, 0.0, 1.0)

vec3 toLinear(vec3 c) { return pow(c, vec3(2.2)); }
float luminance(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

// directions in world space (y is up)
vec3 sunDirW()  { return normalize(mat3(gbufferModelViewInverse) * sunPosition); }
vec3 moonDirW() { return normalize(mat3(gbufferModelViewInverse) * moonPosition); }
vec3 lightDirW() { return normalize(mat3(gbufferModelViewInverse) * shadowLightPosition); }

float dayFactor()   { return smoothstep(-0.10, 0.10, sunDirW().y); }
float nightFactor() { return 1.0 - smoothstep(-0.12, 0.02, sunDirW().y); }

// eyes get used to the light around the player (also used to keep lava and lamps colorful)
float computeExposure(vec3 sunC, vec3 ambC) {
    float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
    float eyeBlock = max(float(eyeBrightnessSmooth.x) / 240.0, float(heldBlockLightValue) / 15.0 * 0.85);
    float skyL = luminance(sunC * 0.3 + ambC) * eyeSky * eyeSky;
    float blockL = 0.9 * pow(eyeBlock, 3.0);
    float L = max(skyL, blockL) + 0.004;
    return clamp(1.35 / pow(L, 0.8), 0.3, 14.0) * EXPOSURE;
}

// short white flash while a lightning bolt is in the sky
float lightningFlash() {
    if (lightningBoltPosition.w < 0.5) return 0.0;
    return 0.6 + 0.4 * sin(frameTimeCounter * 37.0) * sin(frameTimeCounter * 11.0);
}

// ----- noise -----
float hash12(vec2 p) { vec3 p3 = fract(vec3(p.xyx) * 0.1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
float hash13(vec3 p3) { p3 = fract(p3 * 0.1031); p3 += dot(p3, p3.zyx + 31.32); return fract((p3.x + p3.y) * p3.z); }
vec3 hash33(vec3 p3) { p3 = fract(p3 * vec3(0.1031, 0.1030, 0.0973)); p3 += dot(p3, p3.yxz + 33.33); return fract((p3.xxy + p3.yxx) * p3.zyx); }

float noise2(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash12(i), hash12(i + vec2(1, 0)), f.x), mix(hash12(i + vec2(0, 1)), hash12(i + vec2(1, 1)), f.x), f.y);
}
float noise3(vec3 p) {
    vec3 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash13(i), b = hash13(i + vec3(1, 0, 0)), c = hash13(i + vec3(0, 1, 0)), d = hash13(i + vec3(1, 1, 0));
    float e = hash13(i + vec3(0, 0, 1)), g = hash13(i + vec3(1, 0, 1)), h = hash13(i + vec3(0, 1, 1)), k = hash13(i + vec3(1, 1, 1));
    return mix(mix(mix(a, b, f.x), mix(c, d, f.x), f.y), mix(mix(e, g, f.x), mix(h, k, f.x), f.y), f.z);
}
float fbm2(vec2 p, int oct) {
    float s = 0.0, a = 0.5;
    for (int i = 0; i < oct; i++) { s += noise2(p) * a; p = mat2(1.6, 1.2, -1.2, 1.6) * p; a *= 0.5; }
    return s;
}

// ----- shared wind -----
// Same formula as the Aurore Weather mod, so waves, rain, trees and floating boats agree.
// Direction turns slowly during the day; strength follows the weather (0.3 calm, ~0.85 rain, 1.5 storm).
vec2 windDirection() {
    float a = 0.6 + 1.1 * sin(float(worldTime) / 24000.0 * 12.5663706);
    return vec2(cos(a), sin(a));
}
float windStrength() { return 0.3 + rainStrength * 0.55 + thunderStrength * 0.65; }
// 0 = calm, 1 = full storm
float stormFactor() { return saturate((windStrength() - 0.3) / 1.2); }

// changing dither (looks like fine film grain instead of bands)
float dither(vec2 px) {
    return fract(52.9829189 * fract(0.06711056 * px.x + 0.00583715 * px.y) + float(frameCounter % 64) * 0.618034);
}

// ----- packing -----
vec2 signNZ(vec2 v) { return vec2(v.x >= 0.0 ? 1.0 : -1.0, v.y >= 0.0 ? 1.0 : -1.0); }
vec2 encodeNormal(vec3 n) {
    n /= abs(n.x) + abs(n.y) + abs(n.z);
    vec2 e = n.z >= 0.0 ? n.xy : (1.0 - abs(n.yx)) * signNZ(n.xy);
    return e * 0.5 + 0.5;
}
vec3 decodeNormal(vec2 e) {
    e = e * 2.0 - 1.0;
    vec3 n = vec3(e, 1.0 - abs(e.x) - abs(e.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * signNZ(n.xy);
    return normalize(n);
}
float packLightmap(vec2 lm) { return (floor(lm.x * 255.0 + 0.5) * 256.0 + floor(lm.y * 255.0 + 0.5)) / 65535.0; }
vec2 unpackLightmap(float v) { float x = floor(v * 65535.0 + 0.5); return vec2(floor(x / 256.0), mod(x, 256.0)) / 255.0; }

vec2 normLightmap(vec2 lm) { return saturate((lm - 1.0 / 32.0) * 16.0 / 15.0); }

// ----- positions -----
vec3 screenToView(vec2 uv, float depth) {
    vec4 p = gbufferProjectionInverse * vec4(vec3(uv, depth) * 2.0 - 1.0, 1.0);
    return p.xyz / p.w;
}
vec3 viewToScreen(vec3 v) {
    vec4 p = gbufferProjection * vec4(v, 1.0);
    return (p.xyz / p.w) * 0.5 + 0.5;
}
