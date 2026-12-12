// fullscreen pass: sun color, sky light and fog color are worked out once here (4 corners only)
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/common.glsl"
#include "/lib/atmosphere.glsl"
out vec2 texcoord;
flat out vec3 sunCol;
flat out vec3 ambCol;
flat out vec3 fogCol;
void main() {
    texcoord = gl_MultiTexCoord0.xy;
    sunCol = sunLight();
    ambCol = skyAmbient() + vec3(0.55, 0.6, 0.85) * lightningFlash() * 0.8;
    fogCol = (skyColor(vec3(1.0, 0.08, 0.0), 10) + skyColor(vec3(-1.0, 0.08, 0.0), 10) + skyColor(vec3(0.0, 0.08, 1.0), 10) + skyColor(vec3(0.0, 0.08, -1.0), 10)) * 0.25;
    gl_Position = ftransform();
}
