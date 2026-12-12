#version 330 compatibility
#include "/lib/settings.glsl"
uniform sampler2D colortex3;
uniform float viewWidth;
uniform float viewHeight;
uniform int frameCounter;
in vec2 texcoord;
layout(location = 0) out vec4 outColor;

float lum(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

// smooths jagged edges (FXAA)
vec3 fxaa(vec2 uv) {
    vec2 px = 1.0 / vec2(viewWidth, viewHeight);
    vec3 c = texture(colortex3, uv).rgb;
    float lM = lum(c);
    float lNW = lum(texture(colortex3, uv + vec2(-1, -1) * px).rgb);
    float lNE = lum(texture(colortex3, uv + vec2( 1, -1) * px).rgb);
    float lSW = lum(texture(colortex3, uv + vec2(-1,  1) * px).rgb);
    float lSE = lum(texture(colortex3, uv + vec2( 1,  1) * px).rgb);
    float lMin = min(lM, min(min(lNW, lNE), min(lSW, lSE)));
    float lMax = max(lM, max(max(lNW, lNE), max(lSW, lSE)));
    if (lMax - lMin < max(0.04, lMax * 0.12)) return c;
    vec2 dir = vec2(-((lNW + lNE) - (lSW + lSE)), (lNW + lSW) - (lNE + lSE));
    float reduce = max((lNW + lNE + lSW + lSE) * 0.03125, 1.0 / 128.0);
    float rcp = 1.0 / (min(abs(dir.x), abs(dir.y)) + reduce);
    dir = clamp(dir * rcp, -8.0, 8.0) * px;
    vec3 a = 0.5 * (texture(colortex3, uv + dir * (1.0 / 3.0 - 0.5)).rgb + texture(colortex3, uv + dir * (2.0 / 3.0 - 0.5)).rgb);
    vec3 b = a * 0.5 + 0.25 * (texture(colortex3, uv - dir * 0.5).rgb + texture(colortex3, uv + dir * 0.5).rgb);
    float lB = lum(b);
    return (lB < lMin || lB > lMax) ? a : b;
}

void main() {
    vec3 col = fxaa(texcoord);
#ifdef VIGNETTE
    vec2 d = texcoord - 0.5;
    col *= 1.0 - dot(d, d) * 0.45;
#endif
    // tiny noise so dark skies have no color bands
    float n = fract(sin(dot(gl_FragCoord.xy + float(frameCounter % 32), vec2(12.9898, 78.233))) * 43758.5453);
    col += (n - 0.5) / 255.0;
    outColor = vec4(col, 1.0);
}
