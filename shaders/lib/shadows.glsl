// Aurore Ultra - soft sun shadows (contact hardening) with colored glass shadows
uniform sampler2DShadow shadowtex0;
uniform sampler2D shadowtex1;
uniform sampler2D shadowcolor0;

vec3 distortShadow(vec3 p) {
    float f = length(p.xy) * 0.88 + 0.12;
    return vec3(p.xy / f, p.z * 0.2);
}

vec3 shadowCoord(vec3 playerPos, out float f) {
    vec3 sc = (shadowProjection * (shadowModelView * vec4(playerPos, 1.0))).xyz;
    f = length(sc.xy) * 0.88 + 0.12;
    return vec3(sc.xy / f, sc.z * 0.2) * 0.5 + 0.5;
}

vec2 vogel(int i, int n, float rot) {
    float r = sqrt((float(i) + 0.5) / float(n));
    float a = float(i) * 2.39996 + rot;
    return vec2(cos(a), sin(a)) * r;
}

vec3 shadowPCSS(vec3 playerPos, vec3 normalW, float dith) {
    float dist = length(playerPos);
    playerPos += normalW * (0.03 + dist * 0.002);
    float f;
    vec3 p = shadowCoord(playerPos, f);
    if (p.x <= 0.0 || p.x >= 1.0 || p.y <= 0.0 || p.y >= 1.0 || p.z >= 1.0) return vec3(1.0);
    p.z -= 0.00005;
    float texel = 1.0 / float(shadowMapResolution);
    float rot = dith * 2.0 * PI;
    float texelsPerBlock = float(shadowMapResolution) / (2.0 * shadowDistance) / f;
    float depthPerBlock = abs(shadowProjection[2][2]) * 0.2 * 0.5;

    // 1) find what blocks the sun around this point
    float blocker = 0.0, count = 0.0;
    float searchR = 3.0 * texelsPerBlock * SHADOW_SOFTNESS;
    searchR = clamp(searchR, 2.0, 48.0);
    for (int i = 0; i < 16; i++) {
        vec2 o = vogel(i, 16, rot) * searchR * texel;
        float d = texture(shadowtex1, p.xy + o).r;
        if (d < p.z) { blocker += d; count += 1.0; }
    }
    vec3 tint = vec3(1.0);
    if (count < 0.5) {
        // nothing solid: maybe colored glass
        float vis = texture(shadowtex0, p);
        if (vis < 0.99) tint = mix(toLinear(texture(shadowcolor0, p.xy).rgb) * 1.2, vec3(1.0), vis);
        return tint;
    }
    blocker /= count;
    // 2) shadow gets softer the farther the blocker is (like real sun shadows)
    float blocks = (p.z - blocker) / depthPerBlock;
    float radius = clamp(blocks * 0.035 * SHADOW_SOFTNESS * texelsPerBlock, 0.7, 40.0);
    float vis = 0.0;
    for (int i = 0; i < SHADOW_SAMPLES; i++) {
        vec2 o = vogel(i, SHADOW_SAMPLES, rot) * radius * texel;
        vis += texture(shadowtex0, vec3(p.xy + o, p.z));
    }
    vis /= float(SHADOW_SAMPLES);
    // fade at the edge of the shadow distance
    vis = mix(vis, 1.0, smoothstep(shadowDistance * 0.85, shadowDistance, dist));
    return vec3(vis);
}

// quick 4-tap shadow for hand, particles, glass and water
float shadowSimple(vec3 playerPos, vec3 normalW) {
    float dist = length(playerPos);
    playerPos += normalW * (0.03 + dist * 0.002);
    float f;
    vec3 p = shadowCoord(playerPos, f);
    if (p.x <= 0.0 || p.x >= 1.0 || p.y <= 0.0 || p.y >= 1.0 || p.z >= 1.0) return 1.0;
    p.z -= 0.00008;
    float t = 1.0 / float(shadowMapResolution);
    float s = texture(shadowtex0, p + vec3(-0.6, -0.6, 0) * t) + texture(shadowtex0, p + vec3(0.6, -0.6, 0) * t)
            + texture(shadowtex0, p + vec3(-0.6, 0.6, 0) * t) + texture(shadowtex0, p + vec3(0.6, 0.6, 0) * t);
    return mix(s * 0.25, 1.0, smoothstep(shadowDistance * 0.85, shadowDistance, dist));
}
