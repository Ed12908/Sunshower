#include "/lib/world.glsl"
in vec4 tint;
in vec2 uv;
in vec2 lm;
in vec3 playerPos;
uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef;
/* RENDERTARGETS: 0 */
void main() {
    vec4 c = tint;
#ifdef TEXTURED
    c *= texture(gtexture,uv);
#endif
    if (c.a < alphaTestRef) discard;
#ifdef PARTICLES
    c.rgb *= texture(lightmap,lm).rgb;
    c.rgb = mist(c.rgb,playerPos,length(playerPos));
#endif
#ifdef WEATHER
    float gray = dot(c.rgb,vec3(0.25,0.5,0.25));
    c.rgb = mix(c.rgb,gray*vec3(1.25,1.32,1.41),0.78);
    c.a *= 0.47;
#endif
    gl_FragData[0] = c;
}
