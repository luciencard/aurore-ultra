// Aurore Ultra - solid geometry: writes color, normal, light levels and material for the lighting pass
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/lighting.glsl"
#ifdef HAND
#include "/lib/atmosphere.glsl"
#include "/lib/shadows.glsl"
#endif

#ifdef VERTEX
#include "/lib/wind.glsl"
in vec4 mc_Entity;
in vec4 mc_midTexCoord;
out vec2 texcoord;
out vec2 lmcoord;
out vec4 glcolor;
out vec3 normalView;
out vec3 viewPos;
flat out int blockId;
#ifdef TERRAIN
out vec3 worldPosV;
#endif
#ifdef HAND
flat out vec3 sunCol;
flat out vec3 ambCol;
#endif

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    normalView = normalize(gl_NormalMatrix * gl_Normal);
    blockId = int(mc_Entity.x + 0.5);
    vec4 vpos = gl_ModelViewMatrix * gl_Vertex;
#ifdef TERRAIN
    vec3 playerPos = (gbufferModelViewInverse * vpos).xyz;
    vec3 worldPos = playerPos + cameraPosition;
    bool top = gl_MultiTexCoord0.t < mc_midTexCoord.t;
    playerPos += windOffset(worldPos, blockId, top, normLightmap(lmcoord).y);
    // the lava surface slowly heaves
    if (blockId == 10013 && gl_Normal.y > 0.5) playerPos.y += (noise2(worldPos.xz * 0.35 + frameTimeCounter * 0.12) - 0.5) * 0.06;
    worldPosV = worldPos;
    vpos = gbufferModelView * vec4(playerPos, 1.0);
#endif
    viewPos = vpos.xyz;
#ifdef HAND
    sunCol = sunLight();
    ambCol = skyAmbient();
#endif
    gl_Position = gl_ProjectionMatrix * vpos;
}
#endif

#ifdef FRAGMENT
uniform sampler2D gtexture;
uniform vec4 entityColor;
in vec2 texcoord;
in vec2 lmcoord;
in vec4 glcolor;
in vec3 normalView;
in vec3 viewPos;
flat in int blockId;
#ifdef TERRAIN
in vec3 worldPosV;
#endif
#ifdef HAND
flat in vec3 sunCol;
flat in vec3 ambCol;
#endif

#ifdef TERRAIN
// Smooth, slowly flowing lava drawn by the shader (no 16x16 pixels): a dark cooling crust
// broken by glowing cracks, with hot molten areas that move like a thick liquid.
float lavaField(vec2 p, float t) {
    vec2 q = p * 0.45;
    vec2 warp = vec2(fbm2(q + vec2(0.0, t * 0.035), 4), fbm2(q + vec2(5.2, 1.3) - t * 0.03, 4));
    return fbm2(q * 1.7 + warp * 2.2 + vec2(t * 0.02, -t * 0.015), 5);
}
vec3 lavaAlbedo(vec3 wp, vec3 nW, out vec3 bumpW) {
    float t = frameTimeCounter;
    bool top = abs(nW.y) > 0.5;
    // on the sides the lava pours down
    vec2 p = top ? wp.xz : vec2(dot(wp.xz, vec2(abs(nW.z), abs(nW.x))), wp.y + t * 0.45);
    float f = lavaField(p, t);
    // crust plates and the bright cracks between them
    float cells = fbm2(p * 1.3 + f * 1.5 + t * 0.01, 3);
    float crack = 1.0 - smoothstep(0.0, 0.07, abs(cells - 0.5));
    float heat = smoothstep(0.46, 0.8, f) * 0.75 + crack * 0.45 + (top ? 0.0 : 0.3);
    heat = saturate(heat + (noise2(p * 6.0 + t * 0.3) - 0.5) * 0.08);
    vec3 crust = vec3(0.075, 0.022, 0.014);
    vec3 red = vec3(0.78, 0.14, 0.02), orange = vec3(1.0, 0.42, 0.05), yellow = vec3(1.0, 0.68, 0.24);
    vec3 c = mix(crust, red, smoothstep(0.0, 0.35, heat));
    c = mix(c, orange, smoothstep(0.45, 0.8, heat));
    c = mix(c, yellow, smoothstep(0.85, 1.05, heat));
    // bumpy cooled crust, smooth molten parts
    float e = 0.08;
    float fx = lavaField(p + vec2(e, 0.0), t), fz = lavaField(p + vec2(0.0, e), t);
    vec2 g = vec2(f - fx, f - fz) / e * (1.0 - heat) * 0.35;
    bumpW = top ? vec3(g.x, 0.0, g.y) : vec3(0.0);
    return c;
}
#endif

/* RENDERTARGETS: 0,1,2 */
layout(location = 0) out vec4 outColor;
layout(location = 1) out vec4 outNormal;
layout(location = 2) out vec4 outMaterial;

void main() {
    vec4 albedo = texture(gtexture, texcoord) * glcolor;
    if (albedo.a < 0.1) discard;
#ifdef ENTITIES
    albedo.rgb = mix(albedo.rgb, entityColor.rgb, entityColor.a);
#endif
    vec2 lm = normLightmap(lmcoord);
    vec3 n = normalize(normalView);
    float mat = materialFromId(blockId);
#ifdef TERRAIN
    if (blockId == 10013) {
        vec3 nW0 = mat3(gbufferModelViewInverse) * n;
        vec3 bump;
        albedo = vec4(lavaAlbedo(worldPosV, nW0, bump), 1.0);
        n = normalize(n + mat3(gbufferModelView) * bump);
    }
#endif
#ifdef HAND
    // the hand is lit here directly (it is drawn in its own pass)
    int glowId = heldItemId == 20003 ? 10011 : (heldItemId == 20002 ? 10012 : (heldItemId >= 20001 ? 10010 : 0));
    vec3 lin = toLinear(albedo.rgb);
    vec3 nW = mat3(gbufferModelViewInverse) * n;
    vec3 playerPos = mat3(gbufferModelViewInverse) * vec3(0.0, -0.3, 0.0);
    float ndl = max(dot(nW, lightDirW()), 0.0);
    vec3 light = sunCol * ndl * shadowSimple(playerPos, nW) + ambCol * lm.y * lm.y * (0.7 + 0.3 * nW.y)
               + blockLight(max(lm.x, float(heldBlockLightValue) / 15.0)) + minimumLight();
    vec3 col = lin * light + emission(materialFromId(glowId), lin, albedo.rgb);
    outColor = vec4(col, 1.0);
    outNormal = vec4(encodeNormal(n), packLightmap(lm), 1.0);
    outMaterial = vec4(MAT_LIT / 255.0, 0.0, 0.0, 1.0);
#else
    outColor = vec4(albedo.rgb, albedo.a);
    outNormal = vec4(encodeNormal(n), packLightmap(lm), 1.0);
    outMaterial = vec4(mat / 255.0, 0.0, 0.0, 1.0);
#endif
}
#endif
