// Aurore Ultra - wind on leaves, grass, flowers, crops and water plants
// id: 10001 small plant (top moves), 10002 leaves, 10003 tall plant
vec3 windOffset(vec3 worldPos, int id, bool topVertex, float skyLight) {
#ifndef WAVING_FOLIAGE
    return vec3(0.0);
#else
    if (id != 10001 && id != 10002 && id != 10003) return vec3(0.0);
    vec2 windDir = windDirection();
    float ws = windStrength();
    // storms make everything move faster
    float t = frameTimeCounter * (0.75 + ws * 0.85);
    // slow gusts that roll across the land
    float gust = noise2(worldPos.xz * 0.025 - windDir * frameTimeCounter * (0.4 + ws * 1.2)) * 0.75 + 0.35;
    gust *= 0.45 + ws * 1.85;
    float phase = dot(worldPos.xz, windDir) * 0.35;
    vec3 off;
    if (id == 10002) {
        // leaves: the whole tree sways, each leaf shivers a bit
        float sway = sin(t * 1.3 + phase) * 0.045 + sin(t * 2.1 + phase * 1.7) * 0.025;
        vec3 flutter = (hash33(floor(worldPos * 2.0)) - 0.5) * sin(t * 6.5 + worldPos.y * 3.0 + phase * 4.0) * 0.035;
        off = vec3(windDir.x * sway, 0.0, windDir.y * sway) * gust + flutter * gust;
        off.y = sin(t * 2.4 + phase * 2.0 + worldPos.y) * 0.02 * gust;
    } else {
        float amount = (id == 10001) ? (topVertex ? 1.0 : 0.0) : 1.0;
        // plants lean with the wind (more in storms) and wobble around that
        float bend = sin(t * 1.9 + phase) * 0.09 + sin(t * 3.3 + phase * 2.3) * 0.04 + 0.05 + stormFactor() * 0.08;
        off = vec3(windDir.x, 0.0, windDir.y) * bend * gust * amount;
        off.xz += vec2(sin(t * 4.1 + worldPos.x * 2.0), cos(t * 3.7 + worldPos.z * 2.0)) * 0.02 * amount * gust;
    }
    // plants in caves (no wind) move much less
    return off * smoothstep(0.1, 0.6, skyLight) * WIND_STRENGTH;
#endif
}

// slow swaying for kelp and seagrass under water
vec3 underwaterSway(vec3 worldPos) {
    float t = frameTimeCounter;
    return vec3(sin(t * 1.1 + worldPos.y * 0.5 + worldPos.x), 0.0, cos(t * 0.9 + worldPos.y * 0.4 + worldPos.z)) * 0.06 * WIND_STRENGTH;
}
