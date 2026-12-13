// Aurore Ultra - ocean-like waves, rain ripples and caustics

// Big swell that really lifts the water surface. It follows the shared wind and grows with rain
// and storms. Same formula as the Aurore Weather mod (boats and floating things ride on it).
float swellAmplitude() { return mix(0.035, 0.42, pow(stormFactor(), 1.3)) * WATER_WAVES; }
float swell(vec2 p) {
    float t = frameTimeCounter;
    vec2 d = windDirection();
    vec2 d2 = vec2(d.x * 0.921 - d.y * 0.391, d.x * 0.391 + d.y * 0.921);
    vec2 d3 = vec2(d.x * 0.857 + d.y * 0.515, -d.x * 0.515 + d.y * 0.857);
    float k = 0.8 + stormFactor() * 0.6;
    // exp(sin) gives round troughs and sharper crests, like real waves
    float h = exp(sin(dot(p, d) * 0.42 - t * 1.5 * k) - 1.0) * 0.55
            + exp(sin(dot(p, d2) * 0.66 - t * 1.9 * k + 1.3) - 1.0) * 0.30
            + exp(sin(dot(p, d3) * 1.02 - t * 2.4 * k + 4.1) - 1.0) * 0.15;
    return h * 2.0 - 0.75; // about -0.75..1.25, mean near 0
}

// Open-sea swell: long, tall waves (up to ~3 blocks in a storm) far from the player, only on water
// at sea level (oceans, rivers) and only when it rains. Same formula as the Aurore Weather mod.
float oceanAmplitude(float dist, float y) {
    float atSea = 1.0 - smoothstep(1.0, 2.5, abs(y - 62.9));
    float weather = pow(rainStrength, 1.2) * (1.3 + 1.7 * stormFactor());
    return weather * atSea * smoothstep(12.0, 60.0, dist) * WATER_WAVES;
}
float oceanSwell(vec2 p) {
    float t = frameTimeCounter;
    vec2 d = windDirection();
    vec2 d2 = vec2(d.x * 0.94 - d.y * 0.34, d.x * 0.34 + d.y * 0.94);
    float h = exp(sin(dot(p, d) * 0.11 - t * 0.55) - 1.0) * 0.65
            + exp(sin(dot(p, d2) * 0.17 - t * 0.72 + 2.0) - 1.0) * 0.35;
    return h * 2.0 - 0.6; // about -0.6..1.4
}
float oceanFoam(vec2 p, float dist, float y) {
    float A = oceanAmplitude(dist, y);
    if (A < 0.3) return 0.0;
    vec2 q = p + windDirection() * frameTimeCounter * 1.5;
    return smoothstep(0.9, 1.3, oceanSwell(p)) * smoothstep(0.45, 0.7, fbm2(q * 0.5, 3)) * clamp(A * 0.5, 0.0, 1.0);
}

float waterHeight(vec2 p) {
    float t = frameTimeCounter * (0.8 + stormFactor() * 0.7);
    float h = 0.0, w = 1.0, sumW = 0.0;
    float freq = 0.55, speed = 1.3;
    // small waves mostly travel with the wind (more so in storms)
    float spread = mix(3.1, 1.2, stormFactor());
    vec2 wd = windDirection();
    float base = atan(wd.x, wd.y);
    float a = 0.0;
    for (int i = 0; i < 14; i++) {
        vec2 dir = vec2(sin(base + (fract(a / 6.2831853) - 0.5) * spread), cos(base + (fract(a / 6.2831853) - 0.5) * spread));
        float x = dot(dir, p) * freq + t * speed;
        float wave = exp(sin(x) - 1.0);
        float dx = wave * cos(x);
        h += wave * w;
        sumW += w;
        p += dir * -dx * w * 0.38 / freq; // waves push each other (sharper crests)
        w *= 0.8;
        freq *= 1.19;
        speed *= 1.06;
        a += 1232.399963;
    }
    return h / sumW;
}

vec2 rainRipples(vec2 p) {
    vec2 sum = vec2(0.0);
    for (int k = 0; k < 2; k++) {
        vec2 q = p * (1.6 + float(k) * 0.7) + float(k) * 7.3;
        vec2 cell = floor(q);
        for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
            vec2 c = cell + vec2(i, j);
            float h = hash12(c);
            vec2 center = c + 0.5 + (vec2(hash12(c + 3.1), hash12(c + 7.7)) - 0.5) * 0.7;
            float age = fract(frameTimeCounter * 0.9 + h);
            vec2 d = q - center;
            float r = length(d);
            float ring = sin((r - age * 1.2) * 28.0) * smoothstep(0.0, 0.1, age * 1.2 - r + 0.1) * smoothstep(age * 1.2 - 0.35, age * 1.2, r);
            sum += d / max(r, 0.001) * ring * (1.0 - age) * smoothstep(1.0, 0.6, r);
        }
    }
    return sum * 0.25;
}

vec3 waterNormal(vec3 worldPos, float dist) {
    vec2 p = worldPos.xz;
    float e = 0.04;
    float strength = 0.55 * WATER_WAVES * (0.7 + stormFactor() * 1.1) / (1.0 + dist * 0.025);
    float h0 = waterHeight(p);
    float hx = waterHeight(p + vec2(e, 0.0));
    float hz = waterHeight(p + vec2(0.0, e));
    // slope of the big swell
    float A = swellAmplitude();
    float s0 = swell(p), sx = swell(p + vec2(0.25, 0.0)), sz = swell(p + vec2(0.0, 0.25));
    // slope of the open-sea swell
    float O = oceanAmplitude(length(worldPos.xz - cameraPosition.xz), worldPos.y);
    float o0 = 0.0, ox = 0.0, oz = 0.0;
    if (O > 0.001) { o0 = oceanSwell(p); ox = oceanSwell(p + vec2(1.0, 0.0)); oz = oceanSwell(p + vec2(0.0, 1.0)); }
    vec3 n = normalize(vec3((h0 - hx) * strength / e + (s0 - sx) * A / 0.25 + (o0 - ox) * O,
                            1.0,
                            (h0 - hz) * strength / e + (s0 - sz) * A / 0.25 + (o0 - oz) * O));
    if (wetness > 0.01) {
        vec2 r = rainRipples(p) * wetness / (1.0 + dist * 0.08);
        n = normalize(n + vec3(r.x, 0.0, r.y));
    }
    return n;
}

float caustics(vec3 worldPos) {
    vec2 p = worldPos.xz * 0.9 + worldPos.y * 0.2;
    float t = frameTimeCounter * 0.6;
    float c = 0.0;
    for (int i = 0; i < 3; i++) {
        vec2 q = p * (1.0 + float(i) * 0.6) + vec2(t * (0.6 + float(i) * 0.2), -t * 0.4);
        float n = noise2(q + noise2(q * 0.7 + t) * 1.8);
        c += pow(1.0 - abs(n * 2.0 - 1.0), 6.0);
    }
    return c / 3.0;
}

// white foam on wave crests when the wind is strong
float waveFoam(vec2 p) {
    float s = stormFactor();
    if (s < 0.25) return 0.0;
    float crest = smoothstep(0.85, 1.2, swell(p));
    vec2 q = p + windDirection() * frameTimeCounter * 1.2;
    float streaks = fbm2(q * 1.4, 4);
    float bubbles = noise2(q * 9.0) * noise2(q * 4.3 + 7.0);
    return crest * smoothstep(0.5, 0.72, streaks) * smoothstep(0.05, 0.3, bubbles) * smoothstep(0.25, 0.9, s);
}
