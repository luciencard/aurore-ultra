// Aurore Ultra - torches, lava, glowing blocks and the light held in the hand
// material codes (stored in colortex2.r * 255)
const float MAT_NONE = 0.0, MAT_PLANT = 1.0, MAT_LEAVES = 2.0, MAT_TALL = 3.0;
const float MAT_WARM = 10.0, MAT_REDSTONE = 11.0, MAT_SOUL = 12.0, MAT_LAVA = 13.0, MAT_MAGMA = 14.0;
const float MAT_LIT = 250.0; // already lit (hand, particles)

float materialFromId(int id) {
    if (id == 10001) return MAT_PLANT;
    if (id == 10002) return MAT_LEAVES;
    if (id == 10003) return MAT_TALL;
    if (id >= 10010 && id <= 10014) return float(id - 10000);
    return MAT_NONE;
}

float flicker() {
    float t = frameTimeCounter;
    return 0.92 + 0.05 * sin(t * 11.0) + 0.03 * sin(t * 23.0 + 1.3) + 0.03 * noise2(vec2(t * 7.0, 0.5));
}

const vec3 TORCH_COLOR = vec3(1.0, 0.50, 0.20);

vec3 blockLight(float lmx) {
    float l = pow(lmx, 5.0) * 1.8 + pow(lmx, 12.0) * 3.5;
    return TORCH_COLOR * l * flicker();
}

vec3 heldLightColor(int id) {
    if (id == 20002) return vec3(0.25, 0.75, 1.0);  // soul
    if (id == 20003) return vec3(1.0, 0.12, 0.05);  // redstone
    if (id == 20004) return vec3(0.75, 0.9, 1.0);   // sea lantern, end rod
    if (id == 20005) return vec3(1.0, 0.8, 0.45);   // glowstone, froglight
    return TORCH_COLOR;
}

// light from the item the player holds (torch, lantern, lava bucket...)
vec3 handLight(vec3 viewPos, vec3 normalView, bool foliage) {
#ifdef HAND_LIGHT
    float level = float(heldBlockLightValue);
    if (level < 0.5) return vec3(0.0);
    vec3 lp = vec3(0.3, -0.25, -0.2);
    vec3 d = lp - viewPos;
    float dist = length(d);
    float radius = level * 0.75;
    float a = saturate(1.0 - dist / radius);
    float atten = a * a / (1.0 + dist * dist * 0.35);
    float ndl = dot(normalView, d / max(dist, 0.001));
    ndl = foliage ? abs(ndl) * 0.6 + 0.4 : max(ndl, 0.0) * 0.85 + 0.15;
    return heldLightColor(heldItemId) * atten * ndl * level / 15.0 * 4.0 * flicker();
#else
    return vec3(0.0);
#endif
}

// light given off by the block itself
vec3 emission(float mat, vec3 albedoLin, vec3 albedoSrgb) {
    float bright = max(albedoSrgb.r, max(albedoSrgb.g, albedoSrgb.b));
    if (mat == MAT_LAVA) {
        float hot = luminance(albedoSrgb);
        return pow(albedoLin, vec3(1.6)) * (1.5 + hot * hot * 2.5) * LAVA_BRIGHTNESS;
    }
    if (mat == MAT_MAGMA) {
        float m = smoothstep(0.35, 0.75, albedoSrgb.r - albedoSrgb.b * 0.8);
        return pow(albedoLin, vec3(1.35)) * m * 5.0 * LAVA_BRIGHTNESS;
    }
    if (mat == MAT_WARM) return albedoLin * smoothstep(0.55, 0.92, bright) * 7.0 * flicker();
    if (mat == MAT_REDSTONE) return albedoLin * smoothstep(0.45, 0.8, albedoSrgb.r) * step(albedoSrgb.g, 0.45) * 6.0;
    if (mat == MAT_SOUL) return albedoLin * smoothstep(0.5, 0.9, bright) * 6.0 * flicker();
    return vec3(0.0);
}

vec3 minimumLight() {
    return vec3(0.004, 0.0045, 0.006) + vec3(0.35) * nightVision;
}
