// Aurore Ultra - ocean-like waves, rain ripples and caustics
float waterHeight(vec2 p) {
    float t = frameTimeCounter;
    float h = 0.0, w = 1.0, sumW = 0.0;
    float freq = 0.55, speed = 1.3;
    float a = 0.0;
    for (int i = 0; i < 14; i++) {
        vec2 dir = vec2(sin(a), cos(a));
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
    float strength = 0.55 * WATER_WAVES / (1.0 + dist * 0.025);
    float h0 = waterHeight(p);
    float hx = waterHeight(p + vec2(e, 0.0));
    float hz = waterHeight(p + vec2(0.0, e));
    vec3 n = normalize(vec3((h0 - hx) * strength / e, 1.0, (h0 - hz) * strength / e));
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
