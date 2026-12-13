#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
#include "/lib/water.glsl"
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
        // the whole surface rises and falls with the swell (much bigger in storms)
        if (up > 0.5) {
            playerPos.y += swell(w.xz) * swellAmplitude() - swellAmplitude() * 0.35;
            // far out at sea, in the rain: huge rolling waves
            float O = oceanAmplitude(length(playerPos.xz), w.y);
            if (O > 0.001) playerPos.y += oceanSwell(w.xz) * O - O * 0.3;
        }
        vpos = gbufferModelView * vec4(playerPos, 1.0);
    }
    viewPos = vpos.xyz;
    sunCol = sunLight();
    ambCol = skyAmbient();
    gl_Position = gl_ProjectionMatrix * vpos;
}
