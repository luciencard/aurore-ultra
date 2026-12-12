#version 330 compatibility
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
const bool colortex0MipmapEnabled = true;
uniform sampler2D colortex0;
in vec2 texcoord;
flat in vec3 sunCol;
flat in vec3 ambCol;
flat in vec3 fogCol;
/* RENDERTARGETS: 3 */
layout(location = 0) out vec4 outColor;

vec3 bloomTap(float lod) {
    vec2 px = exp2(lod) / vec2(viewWidth, viewHeight);
    vec3 s = textureLod(colortex0, texcoord, lod).rgb * 4.0;
    s += textureLod(colortex0, texcoord + vec2( px.x, 0.0), lod).rgb * 2.0;
    s += textureLod(colortex0, texcoord + vec2(-px.x, 0.0), lod).rgb * 2.0;
    s += textureLod(colortex0, texcoord + vec2(0.0,  px.y), lod).rgb * 2.0;
    s += textureLod(colortex0, texcoord + vec2(0.0, -px.y), lod).rgb * 2.0;
    s += textureLod(colortex0, texcoord + px, lod).rgb;
    s += textureLod(colortex0, texcoord - px, lod).rgb;
    s += textureLod(colortex0, texcoord + vec2(px.x, -px.y), lod).rgb;
    s += textureLod(colortex0, texcoord + vec2(-px.x, px.y), lod).rgb;
    return s / 16.0;
}

// filmic curve (ACES fit)
vec3 aces(vec3 x) {
    const mat3 i = mat3(0.59719, 0.07600, 0.02840, 0.35458, 0.90834, 0.13383, 0.04823, 0.01566, 0.83777);
    const mat3 o = mat3(1.60475, -0.10208, -0.00327, -0.53108, 1.10813, -0.07276, -0.07367, -0.00605, 1.07602);
    vec3 v = i * x;
    vec3 a = v * (v + 0.0245786) - 0.000090537;
    vec3 b = v * (0.983729 * v + 0.4329510) + 0.238081;
    return clamp(o * (a / b), 0.0, 1.0);
}

void main() {
    vec3 col = texture(colortex0, texcoord).rgb;
    vec3 bloom = bloomTap(2.0) * 0.3 + bloomTap(3.0) * 0.25 + bloomTap(4.0) * 0.2 + bloomTap(5.0) * 0.15 + bloomTap(6.0) * 0.1;
    col = mix(col, bloom, 0.07 * BLOOM_STRENGTH * (1.0 + rainStrength));

    float exposure = computeExposure(sunCol, ambCol);
    col *= exposure;

    col = aces(col);
    col = pow(col, vec3(1.0 / 2.2));
    float g = luminance(col);
    col = mix(vec3(g), col, SATURATION * 1.05);
    outColor = vec4(col, 1.0);
}
