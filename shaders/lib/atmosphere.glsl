// Aurore Ultra - physical sky (Rayleigh + Mie scattering), sun and moon light
const float R_PLANET = 6371e3;
const float R_ATMO = 6471e3;
const vec3 BETA_R = vec3(5.8e-6, 13.5e-6, 33.1e-6);
const float BETA_M = 21e-6;
const float H_R = 8e3;
const float H_M = 1.2e3;
const vec3 OZONE = vec3(0.65e-6, 1.88e-6, 0.085e-6);

vec2 raySphere(vec3 ro, vec3 rd, float r) {
    float b = dot(ro, rd), c = dot(ro, ro) - r * r, d = b * b - c;
    if (d < 0.0) return vec2(1e9, -1e9);
    d = sqrt(d);
    return vec2(-b - d, -b + d);
}
float phaseR(float mu) { return 3.0 / (16.0 * PI) * (1.0 + mu * mu); }
float phaseHG(float mu, float g) { float g2 = g * g; return (1.0 - g2) / (4.0 * PI * pow(1.0 + g2 - 2.0 * g * mu, 1.5)); }

vec3 extinction(vec2 od) { return exp(-(BETA_R * od.x + BETA_M * 1.1 * od.y + OZONE * 0.3 * od.x)); }

// light left after crossing the air toward a direction (sun color at the ground)
vec3 transmittanceTo(vec3 dir) {
    vec3 ro = vec3(0.0, R_PLANET + 200.0, 0.0);
    dir.y = max(dir.y, -0.02);
    float len = raySphere(ro, normalize(dir), R_ATMO).y;
    float step = len / 8.0;
    vec2 od = vec2(0.0);
    for (int i = 0; i < 8; i++) {
        float h = length(ro + dir * step * (float(i) + 0.5)) - R_PLANET;
        od += exp(-vec2(h / H_R, h / H_M)) * step;
    }
    return extinction(od);
}

// color of the sky in a direction, lit by a light (sun or moon) in direction l
vec3 atmosphere(vec3 rd, vec3 l, float intensity, int steps) {
    vec3 ro = vec3(0.0, R_PLANET + 200.0, 0.0);
    rd.y = max(rd.y, 0.0) * 0.96 + 0.04;
    rd = normalize(rd);
    float len = raySphere(ro, rd, R_ATMO).y;
    float ds = len / float(steps);
    float mu = dot(rd, l);
    vec3 sumR = vec3(0.0), sumM = vec3(0.0);
    vec2 od = vec2(0.0);
    for (int i = 0; i < steps; i++) {
        vec3 p = ro + rd * ds * (float(i) + 0.5);
        float h = length(p) - R_PLANET;
        vec2 d = exp(-vec2(h / H_R, h / H_M)) * ds;
        od += d;
        // light from the sun reaching this point
        float ll = raySphere(p, l, R_ATMO).y;
        vec2 hp = raySphere(p, l, R_PLANET);
        if (!(hp.x > 0.0 && hp.x < 1e8)) {
            float ls = ll / 4.0;
            vec2 odl = vec2(0.0);
            for (int j = 0; j < 4; j++) {
                float hl = length(p + l * ls * (float(j) + 0.5)) - R_PLANET;
                odl += exp(-vec2(hl / H_R, hl / H_M)) * ls;
            }
            vec3 att = extinction(od + odl);
            sumR += d.x * att;
            sumM += d.y * att;
        }
    }
    return intensity * (sumR * BETA_R * phaseR(mu) + sumM * BETA_M * phaseHG(mu, 0.76));
}

// whole sky without clouds and stars (used for the sky itself and reflections)
vec3 skyColor(vec3 dir, int steps) {
    vec3 s = sunDirW(), m = moonDirW();
    vec3 col = vec3(0.0);
    if (s.y > -0.35) col += atmosphere(dir, s, 40.0, steps);
    if (m.y > -0.35) col += atmosphere(dir, m, 40.0, steps) * vec3(0.0016, 0.0019, 0.0024);
    // tiny base so nights are never pure black
    col += vec3(0.0004, 0.0006, 0.0012);
    // under the horizon: darker ground haze
    col *= mix(1.0, 0.6, smoothstep(0.0, -0.3, dir.y));
    // single scattering makes the horizon too orange: add back some of the light bounced many times
    col = mix(col, vec3(luminance(col)) * vec3(0.82, 0.95, 1.15), saturate(1.0 - abs(dir.y) * 5.0) * 0.45);
    vec3 grey = vec3(luminance(col)) * vec3(0.78, 0.82, 0.9);
    col = mix(col, grey, rainStrength * 0.9);
    return col * (1.0 - 0.55 * rainStrength - 0.2 * thunderStrength);
}

// sun light on the ground (direct) and moon light
vec3 sunLight() {
    vec3 s = sunDirW();
    vec3 t = transmittanceTo(s) * 3.4 * smoothstep(-0.02, 0.06, s.y);
    vec3 m = moonDirW();
    float phase = 1.0 - abs(float(moonPhase) - 4.0) / 4.0; // 1 = full moon
    vec3 moon = transmittanceTo(m) * vec3(0.55, 0.68, 1.0) * 0.045 * (0.35 + 0.65 * phase) * smoothstep(-0.02, 0.06, m.y);
    return (t + moon) * (1.0 - 0.85 * rainStrength) * SUN_STRENGTH;
}

// light coming from the whole sky (shade and sides)
vec3 skyAmbient() {
    vec3 c = skyColor(vec3(0.0, 1.0, 0.0), 8) * 0.55;
    c += skyColor(normalize(vec3(1.0, 0.35, 0.0)), 8) * 0.12;
    c += skyColor(normalize(vec3(-1.0, 0.35, 0.0)), 8) * 0.12;
    c += skyColor(normalize(vec3(0.0, 0.35, 1.0)), 8) * 0.105;
    c += skyColor(normalize(vec3(0.0, 0.35, -1.0)), 8) * 0.105;
    return c * PI * 0.32;
}
