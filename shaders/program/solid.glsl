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
#ifdef HAND
flat in vec3 sunCol;
flat in vec3 ambCol;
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
