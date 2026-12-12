#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/wind.glsl"
in vec4 mc_Entity;
in vec4 mc_midTexCoord;
out vec2 texcoord;
out vec4 glcolor;
flat out int blockId;
void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    glcolor = gl_Color;
    blockId = int(mc_Entity.x + 0.5);
    vec4 vpos = gl_ModelViewMatrix * gl_Vertex;
    vec3 playerPos = (shadowModelViewInverse * vpos).xyz;
    vec2 lm = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    bool top = gl_MultiTexCoord0.t < mc_midTexCoord.t;
    playerPos += windOffset(playerPos + cameraPosition, blockId, top, normLightmap(lm).y);
    vec4 p = gl_ProjectionMatrix * (shadowModelView * vec4(playerPos, 1.0));
    float f = length(p.xy) * 0.88 + 0.12;
    gl_Position = vec4(p.xy / f, p.z * 0.2, p.w);
}
