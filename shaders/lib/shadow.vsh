#include "/lib/world.glsl"
#include "/lib/motion.glsl"
#include "/lib/warp.glsl"
uniform mat4 shadowModelViewInverse;
in vec2 mc_Entity;
in vec2 mc_midTexCoord;
out vec2 uv;
void main() {
    uv = (gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
    vec4 view = gl_ModelViewMatrix*gl_Vertex;
#if defined WIND && !defined SOLID
    if (mc_Entity.x == 10002.0) {
        vec3 pos = (shadowModelViewInverse*view).xyz;
        vec2 light = (gl_TextureMatrix[1]*gl_MultiTexCoord1).xy;
        vec3 moved = sway(pos,mc_Entity.x,mc_midTexCoord.y-gl_MultiTexCoord0.y,sat((light.y-0.03125)*1.06667));
        view.xyz += mat3(gl_ModelViewMatrix)*(moved-pos);
    }
#endif
    gl_Position = vec4(shadowWarp((gl_ProjectionMatrix*view).xyz),1.0);
}
