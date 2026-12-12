#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
in vec2 texcoord; in vec4 glcolor;
/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;
void main() {
    // the overworld sky is drawn by the lighting pass
    if (hasSkylight || renderStage == MC_RENDER_STAGE_STARS || renderStage == MC_RENDER_STAGE_SUNSET) discard;
    outColor = vec4(glcolor.rgb, 1.0);
}
