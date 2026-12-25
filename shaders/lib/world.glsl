#include "/lib/settings.glsl"
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 shadowLightPosition;
uniform vec3 fogColor;
uniform float frameTimeCounter;
uniform float rainStrength;
uniform float far;
uniform int isEyeInWater;
uniform float blindness;
uniform float darknessFactor;
uniform float nightVision;

float sat(float x) { return clamp(x, 0.0, 1.0); }
float square(float x) { return x*x; }
float fifth(float x) { return square(square(x))*x; }
vec3 solarDir() { return mat3(gbufferModelViewInverse) * normalize(sunPosition); }
vec3 keyDir() { return mat3(gbufferModelViewInverse) * normalize(shadowLightPosition); }
float daylight(float y) { return smoothstep(-0.13,0.20,y); }
float dusk(float y) { return (1.0-smoothstep(0.0,0.50,abs(y))) * smoothstep(-0.23,-0.04,y); }

vec3 horizon(vec3 dir, vec3 sun) {
    float day = daylight(sun.y);
    float gold = dusk(sun.y);
    float rim = square(sat(0.52+0.48*dot(dir,sun)));
    vec3 base = mix(vec3(0.065,0.098,0.170),vec3(0.788,0.877,0.950),day);
    base = mix(base, mix(vec3(0.76,0.42,0.46),vec3(1.0,0.562,0.253),rim),gold);
    return mix(base, vec3(0.60,0.675,0.74)*(0.19+0.81*day),rainStrength*0.95);
}

vec3 waterFog() {
    return mix(vec3(0.038,0.266,0.327),fogColor,0.12) * (0.40+0.74*daylight(solarDir().y)+nightVision*0.4);
}

vec3 mist(vec3 rgb, vec3 pos, float dist) {
    float edge = max(length(pos.xz),abs(pos.y))/max(far,1.0);
    vec3 target;
    float weight;
    if (isEyeInWater == 1) {
        target = waterFog();
        weight = 1.0-exp2(-dist*0.068/(WATER_CLARITY+nightVision));
    } else if (isEyeInWater != 0) {
        target = fogColor;
        weight = smoothstep(0.1, isEyeInWater == 2 ? 2.5 : 2.0, dist);
    } else {
#ifdef OVERWORLD
        vec3 dir = pos / max(dist,0.01);
        vec3 sun = solarDir();
        target = horizon(dir,sun);
        float haze = HAZE*(0.0019+0.003*dusk(sun.y)+0.005*rainStrength);
        weight = 1.0-exp2(-dist*haze);
#else
        target = fogColor;
        weight = 1.0-exp2(-dist*0.012*HAZE);
#endif
    }
    weight = mix(weight,1.0,smoothstep(0.68,0.98,edge));
    return mix(rgb,target,weight)*(1.0-max(blindness,darknessFactor)*smoothstep(1.0,13.0,dist));
}
