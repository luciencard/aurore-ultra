#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
#include "/lib/sky.glsl"
#include "/lib/shadows.glsl"
#include "/lib/lighting.glsl"
/*
const int colortex0Format = RGBA16F;
const int colortex1Format = RGBA16;
const int colortex2Format = RGBA8;
const int colortex3Format = RGBA16;
const int colortex4Format = RGBA16;
const vec4 colortex1ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
const vec4 colortex2ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
const vec4 colortex4ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
*/
uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;
in vec2 texcoord;
flat in vec3 sunCol;
flat in vec3 ambCol;
flat in vec3 fogCol;
/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;

float ssao(vec3 vp, vec3 n, float dith) {
#if SSAO_SAMPLES == 0
    return 1.0;
#else
    float occ = 0.0;
    float radius = 0.75;
    for (int i = 0; i < SSAO_SAMPLES; i++) {
        vec3 h = normalize(hash33(vec3(gl_FragCoord.xy, float(i) + dith * 17.0)) * 2.0 - 1.0 + vec3(0.0, 0.0, 1e-3));
        if (dot(h, n) < 0.0) h = -h;
        float s = (float(i) + 1.0) / float(SSAO_SAMPLES);
        vec3 sp = vp + (h + n * 0.15) * radius * mix(0.15, 1.0, s * s);
        vec3 sc = viewToScreen(sp);
        if (sc.x < 0.0 || sc.x > 1.0 || sc.y < 0.0 || sc.y > 1.0) continue;
        float sz = screenToView(sc.xy, texture(depthtex0, sc.xy).r).z;
        float range = smoothstep(0.0, 1.0, radius / abs(vp.z - sz));
        occ += (sz >= sp.z + 0.03 ? 1.0 : 0.0) * range;
    }
    return pow(1.0 - occ / float(SSAO_SAMPLES), 1.6);
#endif
}

// small shadows right where things touch (grass on the ground, corners)
float contactShadow(vec3 vp, vec3 lv, float dith) {
    float dist = length(vp);
    if (dist > 32.0) return 1.0;
    for (int i = 0; i < 14; i++) {
        vec3 p = vp + lv * (0.03 + 0.045 * (float(i) + dith));
        vec3 sc = viewToScreen(p);
        if (sc.x < 0.0 || sc.x > 1.0 || sc.y < 0.0 || sc.y > 1.0) break;
        float sz = screenToView(sc.xy, texture(depthtex0, sc.xy).r).z;
        float diff = sz - p.z;
        if (diff > 0.02 && diff < 0.3) return mix(0.0, 1.0, smoothstep(20.0, 32.0, dist));
    }
    return 1.0;
}

float ggx(vec3 n, vec3 v, vec3 l, float rough) {
    vec3 h = normalize(v + l + vec3(0.0, 1e-4, 0.0));
    float a = rough * rough, a2 = a * a;
    float nh = max(dot(n, h), 0.0), nl = max(dot(n, l), 0.0), nv = max(dot(n, v), 0.001);
    float d = nh * nh * (a2 - 1.0) + 1.0;
    float D = a2 / (PI * d * d);
    float k = a * 0.5;
    float G = (nl / (nl * (1.0 - k) + k)) * (nv / (nv * (1.0 - k) + k));
    float F = 0.04 + 0.96 * pow(1.0 - max(dot(h, v), 0.0), 5.0);
    return D * G * F / (4.0 * nv) ;
}

void main() {
    float depth = texture(depthtex0, texcoord).r;
    vec4 albedo4 = texture(colortex0, texcoord);
    float dith = dither(gl_FragCoord.xy);
    vec3 vp = screenToView(texcoord, depth);
    vec3 dirW = normalize(mat3(gbufferModelViewInverse) * vp);

    if (depth >= 1.0) {
        if (hasSkylight) { vec3 sk = fullSky(dirW, dith, sunCol, ambCol, true); if (any(isnan(sk))) sk = vec3(0.0); outColor = vec4(sk, 1.0); }
        else outColor = vec4(toLinear(albedo4.rgb) * 0.6, 1.0);
        return;
    }
    vec4 matData = texture(colortex2, texcoord);
    float mat = floor(matData.r * 255.0 + 0.5);
    if (mat >= MAT_LIT - 0.5) { outColor = albedo4; return; }

    vec3 albedoSrgb = albedo4.rgb;
    vec3 albedo = toLinear(albedoSrgb);
    vec4 nd = texture(colortex1, texcoord);
    vec3 nV = decodeNormal(nd.rg);
    vec2 lm = unpackLightmap(nd.b);
    vec3 nW = mat3(gbufferModelViewInverse) * nV;
    vec3 playerPos = mat3(gbufferModelViewInverse) * vp + gbufferModelViewInverse[3].xyz;
    vec3 worldPos = playerPos + cameraPosition;
    vec3 L = lightDirW();
    vec3 V = -dirW;
    bool foliage = mat >= MAT_PLANT && mat <= MAT_TALL;
    float NdotL = dot(nW, L);

    float ao = ssao(vp, nV, dith);

    // direct sun (or moon) light
    vec3 direct = vec3(0.0);
    if (hasSkylight && (NdotL > 0.0 || foliage) && L.y > 0.0) {
        vec3 sh = shadowPCSS(playerPos, foliage ? L * 0.5 : nW, dith);
        if (sh.r + sh.g + sh.b > 0.01) {
            vec3 lv = mat3(gbufferModelView) * L;
            sh *= contactShadow(vp, lv, dith);
        }
        sh *= cloudShadow(worldPos);
        float wrap = foliage ? abs(NdotL) * 0.55 + 0.45 : max(NdotL, 0.0);
        direct = sunCol * sh * wrap;
        // light shining through leaves and grass
        if (foliage) direct += sunCol * sh * albedo * pow(saturate(dot(V, -L)), 5.0) * 2.2;
        // sun highlights (shinier when wet)
        float wet = wetness * saturate(nW.y) * smoothstep(0.85, 0.95, lm.y);
        float rough = foliage ? 0.5 : mix(0.65, 0.18, wet);
        if (NdotL > 0.0) direct += sunCol * sh * ggx(nW, V, L, rough) * NdotL / max(albedo + 0.001, vec3(0.08)) * 0.35;
        // wet ground is darker
        albedo *= 1.0 - wet * 0.35;
    }

    // light from the sky in shaded places
    float skyOcc = lm.y * lm.y * (0.72 + 0.28 * nW.y);
    vec3 ambient = ambCol * skyOcc * ao;
    // a bit of sunlight bouncing back from the ground
    ambient += sunCol * 0.06 * skyOcc * saturate(-nW.y * 0.5 + 0.5) * ao;

    vec3 light = direct + ambient + blockLight(lm.x) * mix(1.0, ao, 0.7) + handLight(vp, nV, foliage) + minimumLight() * ao;
    float glowScale = pow(1.2 / computeExposure(sunCol, ambCol), 0.9);
    vec3 col = albedo * light + emission(mat, albedo, albedoSrgb) * glowScale;
    if (any(isnan(col))) col = vec3(0.0);
    outColor = vec4(col, 1.0);
}
