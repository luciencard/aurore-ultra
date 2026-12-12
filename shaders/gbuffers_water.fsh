#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
#include "/lib/shadows.glsl"
#include "/lib/lighting.glsl"
#include "/lib/water.glsl"
uniform sampler2D gtexture;
in vec2 texcoord;
in vec2 lmcoord;
in vec4 glcolor;
in vec3 viewPos;
in vec3 playerPos;
in vec3 normalView;
flat in int blockId;
flat in vec3 sunCol;
flat in vec3 ambCol;
/* RENDERTARGETS: 0,4 */
layout(location = 0) out vec4 outColor;
layout(location = 1) out vec4 outData;
void main() {
    vec2 lm = normLightmap(lmcoord);
    vec3 nGeoW = normalize(mat3(gbufferModelViewInverse) * normalView);
    if (blockId == 10008) {
        // water: only send its shape, the composite pass draws it (reflection, refraction, color)
        vec3 worldPos = playerPos + cameraPosition;
        vec3 nW = nGeoW;
        if (abs(nGeoW.y) > 0.5) {
            nW = waterNormal(worldPos, length(viewPos));
            if (nGeoW.y < 0.0) nW = -nW;
        } else {
            nW = normalize(nGeoW + (vec3(noise2(worldPos.xy * 2.0 + frameTimeCounter), 0.0, noise2(worldPos.zy * 2.0 - frameTimeCounter)) - 0.5) * 0.15);
        }
        vec3 nV = mat3(gbufferModelView) * nW;
        outColor = vec4(0.0);
        outData = vec4(encodeNormal(nV), 0.5 + lm.y * 0.49, 1.0);
        return;
    }
    // glass, ice, slime, honey...: lit here
    vec4 albedo = texture(gtexture, texcoord) * glcolor;
    if (albedo.a < 0.02) discard;
    vec3 lin = toLinear(albedo.rgb);
    float ndl = dot(nGeoW, lightDirW());
    float sh = ndl > 0.0 ? shadowSimple(playerPos, nGeoW) : 0.0;
    vec3 light = sunCol * max(ndl, 0.0) * sh + ambCol * lm.y * lm.y * (0.7 + 0.3 * nGeoW.y) + blockLight(lm.x)
               + handLight(viewPos, normalize(normalView), false) + minimumLight();
    vec3 col = lin * light + emission(materialFromId(blockId), lin, albedo.rgb);
    outColor = vec4(col, albedo.a);
    outData = vec4(encodeNormal(normalize(normalView)), lm.y * 0.49, 1.0);
}
