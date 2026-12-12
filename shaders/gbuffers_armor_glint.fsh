#version 330 compatibility
uniform sampler2D gtexture;
in vec2 texcoord; in vec4 glcolor;
/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;
void main() { vec4 c = texture(gtexture, texcoord) * glcolor; outColor = vec4(c.rgb * 0.6, c.a); }
