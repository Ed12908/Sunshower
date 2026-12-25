#include "/lib/world.glsl"
#include "/lib/motion.glsl"
#ifdef TERRAIN
in vec2 mc_Entity;
in vec2 mc_midTexCoord;
#endif
#ifdef CAST_SHADOWS
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
out vec3 shadowCoord;
#endif
uniform mat4 gbufferModelView;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;

out vec2 uv;
out vec4 tint;
out vec3 playerPos;
out vec3 indirect;
out vec3 direct;
out vec2 lightLevels;
#ifdef WATER
flat out float material;
out vec3 waveNormal;
#endif

void main() {
    uv = (gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
    tint = gl_Color;
    vec4 view = gl_ModelViewMatrix*gl_Vertex;
    vec3 pos = (gbufferModelViewInverse*view).xyz;
    vec3 n = mat3(gbufferModelViewInverse)*(gl_NormalMatrix*gl_Normal);
    vec2 lm = clamp(((gl_TextureMatrix[1]*gl_MultiTexCoord1).xy-0.03125)*1.0666667,0.0,1.0);
    float id = 0.0;
#ifdef TERRAIN
    id = mc_Entity.x;
    vec3 before = pos;
#ifdef WATER
    material = id;
    waveNormal = n;
    if (id == 10001.0 && WAVE_HEIGHT > 0.0) {
        vec3 world = pos+cameraPosition;
        // Move shared top/side vertices together. Pin bottom vertices at block boundaries.
        float freeSurface = smoothstep(0.025,0.19,fract(world.y+0.002));
        vec2 k1 = vec2(0.82,0.44);
        vec2 k2 = vec2(-0.51,1.31);
        float phase1 = dot(world.xz,k1)-3.02195*frameTimeCounter;
        float phase2 = dot(world.xz,k2)-3.71531*frameTimeCounter;
        float amp = (1.0+rainStrength*0.52)*WAVE_HEIGHT*freeSurface;
        pos.y += amp*(0.044*sin(phase1)+0.023*sin(phase2));
        waveNormal.xz -= abs(n.y)*amp*(1.0-smoothstep(21.0,85.0,length(pos)))*(0.044*k1*cos(phase1)+0.023*k2*cos(phase2));
    }
#else
    pos = sway(pos,id,mc_midTexCoord.y-gl_MultiTexCoord0.y,lm.y);
#endif
    view.xyz += mat3(gbufferModelView)*(pos-before);
#endif
    playerPos = pos;
    gl_Position = gl_ProjectionMatrix*view;

    float sky = lm.y*lm.y;
    float lamp = lm.x*lm.x;
#ifdef HAND_LIGHT
    float held = float(max(heldBlockLightValue,heldBlockLightValue2))/15.0;
    lamp = max(lamp,square(sat(held-length(pos)*0.097))*0.91);
#endif
    lightLevels = vec2(lamp,sky);
    float hemi = 0.80+0.20*n.y;
    vec3 warmth = mix(vec3(1.46),vec3(1.93,1.04,0.43),TORCH_WARMTH);
    indirect = vec3(0.009,0.012,0.019)*SHADE_LIFT + warmth*lamp*lamp + 0.18*lamp*warmth;
    direct = vec3(0.0);
#ifdef OVERWORLD
    vec3 sun = solarDir();
    vec3 light = keyDir();
    float day = daylight(sun.y);
    float gold = dusk(sun.y);
    vec3 skyFill = mix(vec3(0.058,0.092,0.162),vec3(0.29,0.383,0.519),day);
    skyFill = mix(skyFill,vec3(0.36,0.241,0.276),gold*0.85);
    indirect += skyFill*hemi*sky*SHADE_LIFT;
    float incidence = max(0.0,dot(n,light));
    if (id == 10002.0 || id == 10003.0) {
        incidence = mix(incidence,0.66,id == 10002.0 ? 0.85 : 0.40);
    }
    vec3 solar = mix(vec3(1.18,0.46,0.174),vec3(1.45,1.266,0.98),smoothstep(0.02,0.65,sun.y));
    vec3 key = mix(vec3(0.094,0.134,0.21),solar,day);
    float transition = smoothstep(0.012,0.12,abs(sun.y));
    direct = key*incidence*transition*smoothstep(0.23,0.97,sky)*(1.0-0.92*rainStrength);
#ifdef CAST_SHADOWS
    float pixel = (2.0*shadowDistance/float(shadowMapResolution));
    float bias = (0.54+length(pos.xz)/shadowDistance)*pixel;
#if SHADOW_TAPS == 4
    bias *= 1.44;
#endif
    vec3 offset = n*(bias*(1.0-0.72*incidence))+light*(0.009+0.22*bias);
    shadowCoord = (shadowProjection*(shadowModelView*vec4(pos+offset,1.0))).xyz;
#endif
#elif defined NETHER
    indirect += vec3(0.29,0.135,0.098)*hemi + 0.17*fogColor;
#else
    indirect += vec3(0.31,0.235,0.415)*hemi;
#endif
    if (id == 10004.0) indirect = max(indirect,vec3(1.80,1.54,1.15));
    indirect += nightVision*vec3(0.84,0.92,0.82);
}
