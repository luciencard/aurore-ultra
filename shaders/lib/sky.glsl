// Aurore Ultra - sun disk, moon with phases, stars, milky way, aurora and volumetric clouds
const float CLOUD_BOTTOM = 230.0;
const float CLOUD_TOP = 370.0;

// sky coordinates that turn with the sun, so stars move during the night
vec3 celestial(vec3 dir) {
    vec3 s = sunDirW();
    float r = radians(sunPathRotation);
    vec3 a = vec3(0.0, sin(r), cos(r));
    a = normalize(a - s * dot(a, s));
    return vec3(dot(dir, s), dot(dir, a), dot(dir, cross(s, a)));
}

vec3 sunDisk(vec3 dir) {
    vec3 s = sunDirW();
    float r = 0.0115;
    float a = acos(clamp(dot(dir, s), -1.0, 1.0));
    if (a > r) return vec3(0.0);
    float limb = pow(max(1.0 - (a / r) * (a / r), 0.0), 0.35);
    return transmittanceTo(s) * 180.0 * limb * smoothstep(r, r * 0.85, a) * (1.0 - rainStrength);
}

vec3 moonDisk(vec3 dir) {
    vec3 m = moonDirW();
    float r = 0.028;
    float a = acos(clamp(dot(dir, m), -1.0, 1.0));
    if (a > r) return vec3(0.0);
    vec3 mx = normalize(cross(m, vec3(0.001, 1.0, 0.0)));
    vec3 my = cross(mx, m);
    vec2 uv = vec2(dot(dir, mx), dot(dir, my)) / sin(r);
    vec3 n = vec3(uv, sqrt(max(1.0 - dot(uv, uv), 0.0)));
    float ph = float(moonPhase) / 8.0 * 2.0 * PI;
    vec3 L = normalize(vec3(sin(ph), 0.0, cos(ph)));
    float lit = smoothstep(-0.06, 0.08, dot(n, L));
    // dark seas and small craters
    float seas = smoothstep(0.45, 0.62, fbm2(uv * 2.2 + 3.0, 4));
    float craters = smoothstep(0.62, 0.75, noise2(uv * 9.0)) * 0.25;
    float albedo = 0.85 - seas * 0.35 - craters;
    vec3 col = vec3(1.0, 0.97, 0.92) * albedo * (lit * 1.2 + 0.012) * pow(n.z, 0.25);
    return col * transmittanceTo(m) * smoothstep(r, r * 0.93, a) * (1.0 - rainStrength) * 0.55;
}

vec3 stars(vec3 dir) {
    vec3 c = celestial(dir);
    vec3 g = c * 210.0;
    vec3 id = floor(g);
    vec3 h = hash33(id);
    vec3 col = vec3(0.0);
    if (h.x > 0.972) {
        vec3 f = fract(g) - 0.5 - (h.yzx - 0.5) * 0.5;
        float b = smoothstep(0.2, 0.0, length(f)) * (h.y * h.y * 1.6 + 0.12);
        b *= 0.75 + 0.25 * sin(frameTimeCounter * (2.0 + h.z * 6.0) + h.x * 50.0);
        vec3 tint = mix(vec3(1.0, 0.75, 0.55), vec3(0.65, 0.78, 1.0), h.z);
        col += tint * b;
    }
#ifdef STARS
    // milky way band
    vec3 nrm = normalize(vec3(0.35, 0.85, 0.4));
    float band = dot(c, nrm);
    float mw = exp(-band * band * 26.0);
    float cloud = noise3(c * 7.0) * 0.6 + noise3(c * 19.0) * 0.4;
    float dust = smoothstep(0.42, 0.7, noise3(c * 11.0 + 4.0));
    col += mix(vec3(0.35, 0.3, 0.6), vec3(0.75, 0.62, 0.55), cloud) * mw * cloud * (1.0 - dust * 0.8) * 0.2;
#endif
    return col * 0.1;
}

vec3 aurora(vec3 dir, float dith) {
    if (dir.y < 0.02) return vec3(0.0);
    vec3 col = vec3(0.0);
    float t = frameTimeCounter * 0.04;
    for (int i = 0; i < 14; i++) {
        float fi = (float(i) + dith) / 14.0;
        float h = 0.8 + fi * 0.9;
        vec2 p = dir.xz / dir.y * h * 0.55;
        float n = fbm2(p * 0.4 + vec2(t, -t * 0.6), 3);
        float curtain = 1.0 - abs(sin(p.x * 0.55 + p.y * 0.25 + n * 5.0 + t * 2.0));
        curtain = pow(curtain, 7.0) * smoothstep(0.35, 0.65, noise2(p * 0.18 + t * 0.3));
        vec3 c = mix(vec3(0.1, 1.0, 0.45), vec3(0.55, 0.2, 1.0), smoothstep(0.25, 1.0, fi));
        col += c * curtain * (1.0 - fi);
    }
    // mostly to the north, faded near the horizon
    float north = smoothstep(0.3, -0.6, dir.z);
    return col * north * smoothstep(0.02, 0.25, dir.y) * 0.006;
}

// ----- volumetric clouds -----
float cloudCoverage(vec2 xz) {
    vec2 w = xz + vec2(frameTimeCounter * 4.0, frameTimeCounter * 1.5);
    float cov = CLOUD_COVERAGE + rainStrength * 0.45 + thunderStrength * 0.1;
    float base = fbm2(w / 1100.0, 5);
    return saturate((base - (1.0 - cov)) * 4.0);
}

float cloudDensity(vec3 p, bool detail) {
    float h = (p.y - CLOUD_BOTTOM) / (CLOUD_TOP - CLOUD_BOTTOM);
    if (h < 0.0 || h > 1.0) return 0.0;
    float d = cloudCoverage(p.xz);
    if (d <= 0.0) return 0.0;
    float top = mix(0.35, 1.0, d);
    float shape = smoothstep(0.0, 0.08, h) * smoothstep(top, top - 0.35, h);
    float dens = d * shape;
    if (dens <= 0.0) return 0.0;
    vec3 w = p + vec3(frameTimeCounter * 6.0, frameTimeCounter * 0.6, frameTimeCounter * 2.5);
    float n = noise3(w / 52.0) * 0.55 + noise3(w / 21.0) * 0.3;
    if (detail) n += noise3(w / 8.0) * 0.15;
    return saturate(dens * 1.4 - n * 0.75 * (1.0 - h * 0.3));
}

// returns light scattered by clouds (rgb) and how much of the sky still shows (a)
vec4 volumetricClouds(vec3 dir, float maxDist, float dith, vec3 lightCol, vec3 ambient) {
#ifndef VOLUMETRIC_CLOUDS
    return vec4(0.0, 0.0, 0.0, 1.0);
#else
    vec3 ro = cameraPosition;
    float t0, t1;
    if (ro.y < CLOUD_BOTTOM) {
        if (dir.y <= 0.0) return vec4(0, 0, 0, 1);
        t0 = (CLOUD_BOTTOM - ro.y) / dir.y; t1 = (CLOUD_TOP - ro.y) / dir.y;
    } else if (ro.y > CLOUD_TOP) {
        if (dir.y >= 0.0) return vec4(0, 0, 0, 1);
        t0 = (CLOUD_TOP - ro.y) / dir.y; t1 = (CLOUD_BOTTOM - ro.y) / dir.y;
    } else {
        t0 = 0.0; t1 = dir.y > 0.0 ? (CLOUD_TOP - ro.y) / dir.y : (dir.y < 0.0 ? (CLOUD_BOTTOM - ro.y) / dir.y : 3000.0);
    }
    t1 = min(t1, t0 + 3000.0);
    t1 = min(t1, maxDist);
    if (t0 > 9000.0 || t1 <= t0) return vec4(0, 0, 0, 1);
    float ds = (t1 - t0) / float(CLOUD_STEPS);
    vec3 l = lightDirW();
    float mu = dot(dir, l);
    float phase = mix(phaseHG(mu, 0.8), phaseHG(mu, -0.25), 0.35) * 4.0 * PI * 0.25 + 0.15;
    vec3 scat = vec3(0.0);
    float T = 1.0;
    for (int i = 0; i < CLOUD_STEPS; i++) {
        vec3 p = ro + dir * (t0 + ds * (float(i) + dith));
        float d = cloudDensity(p, true);
        if (d < 0.005) continue;
        float sigma = d * 0.075;
        // how much sun reaches this point through the cloud above it
        float od = 0.0;
        float ls = 14.0;
        for (int j = 0; j < CLOUD_LIGHT_STEPS; j++) {
            od += cloudDensity(p + l * ls * (float(j) + 0.5), false) * ls;
            ls *= 1.35;
        }
        float lightT = exp(-od * 0.075) * 0.8 + exp(-od * 0.075 * 0.25) * 0.2;
        float powder = 1.0 - exp(-sigma * 40.0);
        float h = (p.y - CLOUD_BOTTOM) / (CLOUD_TOP - CLOUD_BOTTOM);
        vec3 S = (lightCol * lightT * phase * mix(0.5, 1.0, powder) + ambient * (0.35 + 0.65 * h)) * (1.0 - 0.45 * rainStrength - 0.25 * thunderStrength);
        float stepT = exp(-sigma * ds);
        scat += T * S * (1.0 - stepT);
        T *= stepT;
        if (T < 0.015) break;
    }
    // far clouds fade into the haze
    float fade = exp(-t0 / 7000.0);
    return vec4(scat * fade, mix(1.0, T, fade));
#endif
}

// shadow of the clouds on the ground (0 = fully shaded)
float cloudShadow(vec3 worldPos) {
#ifdef CLOUD_SHADOWS
    vec3 l = lightDirW();
    if (l.y < 0.05) return 1.0;
    vec3 p = worldPos + l * ((CLOUD_BOTTOM + 40.0 - worldPos.y) / l.y);
    return 1.0 - cloudCoverage(p.xz) * 0.8;
#else
    return 1.0;
#endif
}

// full sky: air, sun, moon, stars, aurora, clouds
vec3 fullSky(vec3 dir, float dith, vec3 lightCol, vec3 ambient, bool withSun) {
    vec3 col = skyColor(dir, 16);
    float night = nightFactor() * (1.0 - rainStrength);
    if (night > 0.0) {
        col += stars(dir) * night * smoothstep(-0.05, 0.15, dir.y);
#ifdef AURORA
        col += aurora(dir, dith) * night;
#endif
    }
    if (withSun) col += sunDisk(dir) + moonDisk(dir);
    vec4 c = volumetricClouds(dir, 1e9, dith, lightCol, ambient);
    return col * c.a + c.rgb;
}
