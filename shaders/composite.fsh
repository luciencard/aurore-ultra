#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
#include "/lib/sky.glsl"
#include "/lib/shadows.glsl"
#include "/lib/water.glsl"
uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex4;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
in vec2 texcoord;
flat in vec3 sunCol;
flat in vec3 ambCol;
flat in vec3 fogCol;
/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;

const vec3 WATER_ABSORB = vec3(0.42, 0.11, 0.075);
vec3 waterScatter() { return vec3(0.004, 0.028, 0.045) * (sunCol * 0.3 + ambCol) ; }

// screen-space reflections: follow the reflected ray through the depth buffer
vec4 traceReflection(vec3 vp, vec3 dir, float dith, int steps) {
    float stepLen = 0.25 + length(vp) * 0.015;
    float t = stepLen * dith;
    vec3 sc;
    for (int i = 0; i < steps; i++) {
        t += stepLen;
        vec3 p = vp + dir * t;
        if (p.z > -near) break;
        sc = viewToScreen(p);
        if (sc.x < 0.0 || sc.x > 1.0 || sc.y < 0.0 || sc.y > 1.0) break;
        float d = texture(depthtex1, sc.xy).r;
        float sz = screenToView(sc.xy, d).z;
        if (d >= 1.0) {
            // ray reached the sky: use it (it has the clouds)
            if (t > 30.0) {
                vec2 e = min(sc.xy, 1.0 - sc.xy);
                return vec4(texture(colortex0, sc.xy).rgb, saturate(min(e.x, e.y) * 10.0));
            }
        } else if (p.z < sz && sz - p.z < stepLen * 2.5 + 0.3) {
            // refine the hit
            float a = t - stepLen, b = t;
            for (int k = 0; k < 6; k++) {
                float m = (a + b) * 0.5;
                vec3 q = vp + dir * m;
                vec3 qs = viewToScreen(q);
                float qz = screenToView(qs.xy, texture(depthtex1, qs.xy).r).z;
                if (q.z < qz) b = m; else a = m;
            }
            sc = viewToScreen(vp + dir * b);
            vec2 e = min(sc.xy, 1.0 - sc.xy);
            float fade = saturate(min(e.x, e.y) * 10.0);
            return vec4(texture(colortex0, sc.xy).rgb, fade);
        }
        stepLen *= 1.16;
    }
    return vec4(0.0);
}

vec3 reflectionColor(vec3 vp, vec3 nV, float skyLight, float dith, int steps) {
    vec3 R = reflect(normalize(vp), nV);
    vec3 Rw = mat3(gbufferModelViewInverse) * R;
    vec3 sky = vec3(0.0);
    if (hasSkylight) {
        sky = skyColor(Rw, 10);
        if (nightFactor() > 0.0) sky += stars(Rw) * nightFactor() * (1.0 - rainStrength);
        vec4 cl = volumetricClouds(Rw, 1e9, dith, sunCol, ambCol);
        sky = sky * cl.a + cl.rgb;
    } else sky = fogCol;
    sky *= skyLight * skyLight;
    vec4 ssr = traceReflection(vp, R, dith, steps);
    return mix(sky, ssr.rgb, ssr.a);
}

float ggxSpec(vec3 n, vec3 v, vec3 l, float rough) {
    vec3 h = normalize(v + l + vec3(0.0, 1e-4, 0.0));
    float a2 = pow(rough, 4.0);
    float nh = max(dot(n, h), 0.0);
    float d = nh * nh * (a2 - 1.0) + 1.0;
    return a2 / (PI * d * d) * max(dot(n, l), 0.0) * 0.25;
}

void main() {
    vec3 col = texture(colortex0, texcoord).rgb;
    float d0 = texture(depthtex0, texcoord).r;
    float d1 = texture(depthtex1, texcoord).r;
    vec3 vp0 = screenToView(texcoord, d0);
    vec3 vp1 = screenToView(texcoord, d1);
    vec3 V = normalize(vp0);
    vec3 dirW = mat3(gbufferModelViewInverse) * V;
    float dith = dither(gl_FragCoord.xy);
    vec4 wd = texture(colortex4, texcoord);
    bool isWater = wd.a > 0.5 && wd.b >= 0.5;
    bool isGlass = wd.a > 0.5 && wd.b < 0.5;
    vec3 L = lightDirW();
    vec3 Lv = mat3(gbufferModelView) * L;
    float dist0 = length(vp0);

    if (isWater) {
        vec3 n = decodeNormal(wd.rg);
        float skyLight = (wd.b - 0.5) / 0.49;
        if (dot(n, V) > 0.0) n = reflect(n, V) ; // keep the normal facing us
        vec3 playerPos0 = mat3(gbufferModelViewInverse) * vp0 + gbufferModelViewInverse[3].xyz;
        vec3 nW = mat3(gbufferModelViewInverse) * n;
        if (isEyeInWater == 0) {
            // what we see through the water, bent by the waves
            float depthDiff = length(vp1) - dist0;
            vec3 rd = refract(V, n, 1.0 / 1.333);
            vec3 target = vp0 + rd * clamp(depthDiff, 0.0, 4.0);
            vec2 ruv = viewToScreen(target).xy;
            if (ruv.x < 0.0 || ruv.x > 1.0 || ruv.y < 0.0 || ruv.y > 1.0 || texture(depthtex0, ruv).r > texture(depthtex1, ruv).r || texture(colortex4, ruv).b < 0.5) ruv = texcoord;
            vec3 behind = texture(colortex0, ruv).rgb;
            float d1r = texture(depthtex1, ruv).r;
            vec3 vp1r = screenToView(ruv, d1r);
            float wdist = d1r >= 1.0 ? 64.0 : length(vp1r - vp0);
#ifdef WATER_CAUSTICS
            vec3 bottomW = mat3(gbufferModelViewInverse) * vp1r + gbufferModelViewInverse[3].xyz + cameraPosition;
            float c = caustics(bottomW);
            behind *= mix(1.0, 0.7 + c * 1.1, exp(-wdist * 0.18) * dayFactor() * skyLight * (1.0 - rainStrength * 0.7));
#endif
            vec3 trans = exp(-WATER_ABSORB * wdist);
            vec3 under = behind * trans + waterScatter() * skyLight * (1.0 - trans);
            vec3 refl = reflectionColor(vp0, n, skyLight, dith, SSR_STEPS);
            float fres = 0.02 + 0.98 * pow(1.0 - saturate(dot(-V, n)), 5.0);
            col = mix(under, refl, fres);
            // foam on the crests in strong wind
            float foam = waveFoam(playerPos0.xz + cameraPosition.xz) * exp(-dist0 * 0.012);
            foam = max(foam, oceanFoam(playerPos0.xz + cameraPosition.xz, length(playerPos0.xz), playerPos0.y + cameraPosition.y) * exp(-dist0 * 0.003));
            col = mix(col, (sunCol * max(L.y, 0.0) * 0.8 + ambCol * 1.4) * skyLight + 0.002, foam * 0.6);
            // sparkle of the sun on the waves
            float sh = shadowSimple(playerPos0, vec3(0.0, 0.1, 0.0)) * cloudShadow(playerPos0 + cameraPosition);
            col += min(sunCol * sh * ggxSpec(n, -V, Lv, 0.07) * fres * 6.0 * (1.0 - rainStrength), vec3(400.0));
        } else {
            // seen from under the water: the surface is a bright, wavy ceiling
            vec3 rd = refract(V, n, 1.333);
            if (dot(rd, rd) < 0.01) col = waterScatter() * skyLight * 0.5; // total reflection
            else {
                vec2 ruv = clamp(texcoord + n.xy * 0.03, 0.0, 1.0);
                col = texture(colortex0, ruv).rgb;
            }
        }
    } else if (isGlass) {
        vec3 n = decodeNormal(wd.rg);
        float skyLight = wd.b / 0.49;
        float fres = 0.04 + 0.96 * pow(1.0 - saturate(dot(-V, n)), 5.0);
        col += reflectionColor(vp0, n, skyLight, dith, SSR_STEPS / 2) * fres * 0.8;
    } else if (d0 < 1.0 && isEyeInWater == 0) {
#ifdef WET_SURFACES
        // puddles and shiny wet ground when it rains
        if (wetness > 0.02) {
            float mat = floor(texture(colortex2, texcoord).r * 255.0 + 0.5);
            vec4 nd = texture(colortex1, texcoord);
            vec3 nV = decodeNormal(nd.rg);
            vec2 lm = unpackLightmap(nd.b);
            vec3 nW = mat3(gbufferModelViewInverse) * nV;
            vec3 worldPos = mat3(gbufferModelViewInverse) * vp0 + gbufferModelViewInverse[3].xyz + cameraPosition;
            float puddle = smoothstep(0.45, 0.65, fbm2(worldPos.xz * 0.12, 3));
            float wet = wetness * smoothstep(0.9, 1.0, nW.y) * smoothstep(0.88, 0.96, lm.y) * mix(0.3, 1.0, puddle) * step(mat, 9.0) * step(dist0, 90.0);
            if (wet > 0.02) {
                vec3 nn = nV;
                vec2 r = rainRipples(worldPos.xz) * puddle * wetness;
                nn = normalize(nV + mat3(gbufferModelView) * vec3(r.x, 0.0, r.y));
                float fres = 0.02 + 0.98 * pow(1.0 - saturate(dot(-V, nn)), 5.0);
                col += reflectionColor(vp0, nn, lm.y, dith, SSR_STEPS / 2) * fres * wet;
            }
        }
#endif
    }

    // ----- fog and air -----
    float viewDist = d0 >= 1.0 ? 1e9 : dist0;
    if (isEyeInWater == 1) {
#ifdef WATER_CAUSTICS
        if (d0 < 1.0) {
            vec3 wp = mat3(gbufferModelViewInverse) * vp0 + gbufferModelViewInverse[3].xyz + cameraPosition;
            col *= mix(1.0, 0.65 + caustics(wp) * 1.3, dayFactor() * exp(-dist0 * 0.08) * (1.0 - rainStrength * 0.7));
        }
#endif
        vec3 trans = exp(-WATER_ABSORB * 2.2 * min(viewDist, 96.0));
        float sky = float(eyeBrightnessSmooth.y) / 240.0;
        col = col * trans + waterScatter() * (0.15 + sky * 0.85) * (1.0 - trans);
    } else if (isEyeInWater == 2) {
        col = mix(col, vec3(1.0, 0.28, 0.04) * 3.0, 1.0 - exp(-min(viewDist, 30.0) * 1.2));
    } else if (isEyeInWater == 3) {
        col = mix(col, vec3(0.75, 0.82, 0.9) * (ambCol + 0.05), 1.0 - exp(-min(viewDist, 30.0) * 1.5));
    } else if (d0 < 1.0) {
        vec3 worldPos = mat3(gbufferModelViewInverse) * vp0 + gbufferModelViewInverse[3].xyz + cameraPosition;
        float heightFade = exp(-max(worldPos.y - 62.0, 0.0) / 48.0);
        float density = 0.0006 * FOG_DENSITY * (1.0 + rainStrength * 3.5) * mix(0.4, 1.0, heightFade);
        if (!hasSkylight) density = 0.006 * FOG_DENSITY;
        float trans = exp(-dist0 * density);
        vec3 fc = hasSkylight ? fogCol + sunCol * phaseHG(dot(dirW, L), 0.6) * 0.15 : toLinear(fogColor) * 0.4;
        col = col * trans + fc * (1.0 - trans);
        // hide the edge of the loaded world in the sky
        float border = smoothstep(far * 0.72, far, dist0);
        if (border > 0.0 && hasSkylight) col = mix(col, skyColor(normalize(vec3(dirW.x, max(dirW.y, 0.03), dirW.z)), 10), border);
    }

#ifdef VOLUMETRIC_LIGHT
    // rays of light through trees, windows and water
    if (hasSkylight && L.y > 0.0) {
        float maxD = min(viewDist, isEyeInWater == 1 ? 48.0 : 160.0);
        float ds = maxD / float(VL_STEPS);
        float mu = dot(dirW, L);
        bool water = isEyeInWater == 1;
        float morning = 1.0 - smoothstep(0.05, 0.4, sunDirW().y);
        float dens = water ? 0.02 : 0.0018 * VL_DENSITY * (1.0 + morning * 3.0) * (1.0 - rainStrength * 0.75) * (1.0 - nightFactor() * 0.4);
        float phase = water ? mix(phaseHG(mu, 0.6), 0.08, 0.3) : mix(phaseHG(mu, 0.76), 0.08, 0.25);
        vec3 vl = vec3(0.0);
        vec3 T = vec3(1.0);
        for (int i = 0; i < VL_STEPS; i++) {
            vec3 p = dirW * ds * (float(i) + dith) + gbufferModelViewInverse[3].xyz;
            float f;
            vec3 sp = shadowCoord(p, f);
            float s = 1.0;
            if (sp.x > 0.0 && sp.x < 1.0 && sp.y > 0.0 && sp.y < 1.0 && sp.z < 1.0) s = texture(shadowtex0, vec3(sp.xy, sp.z - 0.0001));
            s *= cloudShadow(p + cameraPosition);
            vec3 stepT = water ? exp(-WATER_ABSORB * 1.4 * ds) : vec3(exp(-dens * ds));
            vec3 light = water ? sunCol * vec3(0.3, 0.75, 0.8) : sunCol;
            vl += T * light * s * phase * dens * ds;
            T *= stepT;
        }
        float eyeSky = smoothstep(0.0, 0.6, float(eyeBrightnessSmooth.y) / 240.0);
        col += vl * (water ? 1.0 : mix(0.15, 1.0, eyeSky));
    }
#endif
    col *= 1.0 - blindness * 0.95;
    col *= 1.0 - darknessFactor * 0.9;
    if (any(isnan(col)) || any(isinf(col))) col = vec3(0.0);
    outColor = vec4(min(col, vec3(30000.0)), 1.0);
}
