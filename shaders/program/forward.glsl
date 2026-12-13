// Aurore Ultra - things drawn after the lighting pass: particles, rain, beams, outlines
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
#include "/lib/shadows.glsl"
#include "/lib/lighting.glsl"

#ifdef VERTEX
out vec2 texcoord;
out vec2 lmcoord;
out vec4 glcolor;
out vec3 playerPos;
out vec3 normalW;
flat out vec3 sunCol;
flat out vec3 ambCol;
void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    vec4 vpos = gl_ModelViewMatrix * gl_Vertex;
    playerPos = (gbufferModelViewInverse * vpos).xyz;
#ifdef WEATHER
    // rain falls slanted, pushed by the wind (top of each streak is upwind)
    playerPos.xz -= windDirection() * playerPos.y * (windStrength() - 0.2) * 0.45;
    vpos = gbufferModelView * vec4(playerPos, 1.0);
#endif
    normalW = mat3(gbufferModelViewInverse) * normalize(gl_NormalMatrix * gl_Normal);
    sunCol = sunLight();
    ambCol = skyAmbient();
    gl_Position = gl_ProjectionMatrix * vpos;
}
#endif

#ifdef FRAGMENT
uniform sampler2D gtexture;
in vec2 texcoord;
in vec2 lmcoord;
in vec4 glcolor;
in vec3 playerPos;
in vec3 normalW;
flat in vec3 sunCol;
flat in vec3 ambCol;
/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;
void main() {
    vec4 c = texture(gtexture, texcoord) * glcolor;
    if (c.a < 0.02) discard;
    vec2 lm = normLightmap(lmcoord);
#if !defined WEATHER
    // some particles (block bits, dust) arrive without a lightmap: use the light around the camera
    lm.y = max(lm.y, eyeBrightnessSmooth.y / 240.0 * 0.9);
#endif
    vec3 lin = toLinear(c.rgb);
#if defined WEATHER
    // rain and snow: thin, pale and see-through
    // rain drops: thin streaks lit by the grey sky (and by lightning)
    vec3 light = ambCol * 2.2 * lm.y + sunCol * 0.1 + blockLight(lm.x) * 0.6 + minimumLight();
    outColor = vec4(vec3(luminance(lin)) * light * vec3(0.8, 0.88, 1.0), c.a * 0.22);
#elif defined EMISSIVE
    outColor = vec4(lin * 5.0, c.a);
#elif defined LIGHTNING
    outColor = vec4(vec3(0.75, 0.8, 1.0) * 60.0, 1.0);
#elif defined BASIC
    outColor = vec4(lin * 0.6, c.a);
#else
    float sh = shadowSimple(playerPos, vec3(0.0));
    vec3 light = sunCol * 0.7 * sh + ambCol * lm.y * lm.y + blockLight(lm.x) + handLight(mat3(gbufferModelView) * playerPos, vec3(0.0, 0.0, 1.0), true) + minimumLight();
    vec3 col = lin * light;
    // grey particles (smoke, clouds of dust) are soft and let light through
    float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    if (sat < 0.08 && lm.x < 0.97) {
        col = lin * (mix(ambCol, vec3(luminance(ambCol)), 0.7) * lm.y * 1.3 + sunCol * sh * (0.35 + 0.65 * phaseHG(dot(normalize(playerPos), lightDirW()), 0.5) * 4.0) + blockLight(lm.x) + minimumLight());
        c.a *= 0.7;
    }
    // water drops (rain splashes, spray): bright and see-through, lit by the sky
    if (c.b > c.r + 0.08 && c.b >= c.g && lm.x < 0.97) {
        col = lin * (ambCol * (1.5 + lm.y * 2.5) + sunCol * sh * 0.5 + blockLight(lm.x)) + ambCol * 0.15;
        c.a *= 0.5;
    }
    // fire and lava sparks glow
    if (lm.x > 0.97 && luminance(c.rgb) > 0.5) col = lin * 6.0;
    outColor = vec4(col, c.a);
#endif
}
#endif
