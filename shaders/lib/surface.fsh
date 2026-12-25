#include "/lib/world.glsl"
uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform vec4 entityColor;
in vec2 uv;
in vec4 tint;
in vec3 playerPos;
in vec3 indirect;
in vec3 direct;
in vec2 lightLevels;
#ifdef CAST_SHADOWS
#include "/lib/warp.glsl"
uniform sampler2DShadow shadowtex0;
in vec3 shadowCoord;
#endif
#ifdef WATER
#include "/lib/water.glsl"
#endif

float sunVisibility(float dist) {
#ifdef CAST_SHADOWS
    if (dist >= shadowDistance) return 1.0;
    vec3 coord = shadowWarp(shadowCoord)*0.5+0.5;
    if (any(lessThan(coord,vec3(0.002))) || any(greaterThan(coord,vec3(0.998)))) return 1.0;
#if SHADOW_TAPS == 4
    vec2 d = vec2(0.76,0.32)/float(shadowMapResolution);
    vec2 e = vec2(-d.y,d.x);
    float vis = (texture(shadowtex0,coord+vec3(d,0.0))+texture(shadowtex0,coord-vec3(d,0.0))+
                 texture(shadowtex0,coord+vec3(e,0.0))+texture(shadowtex0,coord-vec3(e,0.0)))*0.25;
#else
    float vis = texture(shadowtex0,coord);
#endif
    return mix(vis,1.0,smoothstep(0.68,0.99,dist/shadowDistance));
#else
    return 1.0;
#endif
}

/* RENDERTARGETS: 0 */
void main() {
    vec4 base = texture(gtexture,uv)*tint;
    if (base.a < alphaTestRef) discard;
#ifdef ENTITY
    base.rgb = mix(base.rgb,entityColor.rgb,entityColor.a);
#endif
    float dist = length(playerPos);
    float vis = sunVisibility(dist);
#ifdef WATER
    if (material == 10001.0) {
        gl_FragData[0] = ocean(dist,vis);
        return;
    }
#endif
    vec3 color = base.rgb*sqrt(max(indirect+direct*vis,vec3(0.0)));
    // Keep pale sand and snow textured under noon sunlight.
    vec3 excess = max(color-0.76,vec3(0.0));
    color = min(color,vec3(0.76))+excess/(1.0+3.8*excess);
#ifndef HAND
    color = mist(color,playerPos,dist);
#endif
    gl_FragData[0] = vec4(color,base.a);
}
