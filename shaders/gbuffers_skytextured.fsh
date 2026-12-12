#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
uniform sampler2D gtexture;
in vec2 texcoord; in vec4 glcolor;
/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;
void main() {
    if (hasSkylight) discard; // our own sun and moon
    outColor = texture(gtexture, texcoord) * glcolor;
}
