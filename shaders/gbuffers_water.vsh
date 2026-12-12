#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
in vec4 mc_Entity;
out vec2 texcoord;
out vec2 lmcoord;
out vec4 glcolor;
out vec3 viewPos;
out vec3 playerPos;
out vec3 normalView;
flat out int blockId;
flat out vec3 sunCol;
flat out vec3 ambCol;
void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    blockId = int(mc_Entity.x + 0.5);
    normalView = normalize(gl_NormalMatrix * gl_Normal);
    vec4 vpos = gl_ModelViewMatrix * gl_Vertex;
    playerPos = (gbufferModelViewInverse * vpos).xyz;
    if (blockId == 10008) {
        // the water surface gently rises and falls
        vec3 w = playerPos + cameraPosition;
        float up = (mat3(gbufferModelViewInverse) * normalView).y;
        if (up > 0.5) playerPos.y += (sin(frameTimeCounter * 1.4 + w.x * 0.7 + w.z * 0.4) * 0.5 + sin(frameTimeCounter * 2.1 - w.z * 0.9) * 0.3 - 0.8) * 0.025 * WATER_WAVES;
        vpos = gbufferModelView * vec4(playerPos, 1.0);
    }
    viewPos = vpos.xyz;
    sunCol = sunLight();
    ambCol = skyAmbient();
    gl_Position = gl_ProjectionMatrix * vpos;
}
