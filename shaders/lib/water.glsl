#include "/lib/atmosphere.glsl"
in vec3 waveNormal;
flat in float material;
uniform sampler2D depthtex1;
uniform float wadingSpeed;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferModelView;

float eyeDepth(float d) {
    return 1.0/(gbufferProjectionInverse[2].w*(d*2.0-1.0)+gbufferProjectionInverse[3].w);
}

#if defined SHORE_REFLECTIONS && defined OVERWORLD
uniform sampler2D colortex4;
// A bounded reflection ray against opaque depth. Fade to sky at the screen border.
vec3 shoreline(vec3 sky, vec3 ray, vec3 origin) {
    vec3 v = (gbufferModelView*vec4(origin,1.0)).xyz;
    vec3 r = mat3(gbufferModelView)*ray;
    float prev = 0.0;
    for (int i=0; i<10; i++) {
        float t = 0.28*float((i+1)*(i+1));
        vec3 at = v+r*t;
        if (at.z > -0.15) break;
        vec4 clip = gbufferProjection*vec4(at,1.0);
        vec2 st = 0.5+0.5*clip.xy/clip.w;
        vec2 border = min(st,1.0-st);
        if (min(border.x,border.y)<0.005) break;
        float diff = -at.z-eyeDepth(textureLod(depthtex1,st,0.0).r);
        if (diff > 0.0) {
            if (diff > 0.8+t-prev) break;
            float fade = smoothstep(0.005,0.085,min(border.x,border.y));
            return mix(sky,textureLod(colortex4,st,0.0).rgb,fade*0.86);
        }
        prev = t;
    }
    return sky;
}
#endif

vec4 ocean(float dist, float visibility) {
    vec3 incident = playerPos/max(dist,0.001);
    vec3 n = normalize(waveNormal);
    vec2 p = playerPos.xz + cameraPosition.xz;
    if (abs(n.y)<0.6) p += vec2(0.1,1.4)*(playerPos.y+cameraPosition.y-frameTimeCounter*1.3);
    float closeUp = 1.0-smoothstep(24.0,116.0,dist);
    vec2 ripple = texture(noisetex,p*vec2(0.051,0.096)+vec2(0.015625,0.0078125)*frameTimeCounter).gb-0.5;
#if WATER_DETAIL >= 2
    ripple += (texture(noisetex,p.yx*vec2(0.163,-0.105)-vec2(0.012207,0.021484)*frameTimeCounter).bg-0.5)*0.58*closeUp;
#endif
#if WATER_DETAIL == 3
    ripple += (texture(noisetex,p*0.375+vec2(-0.024414,0.021484)*frameTimeCounter).gb-0.5)*0.38*closeUp;
#endif
    n.xz += ripple*(0.029+0.131*closeUp)*(1.0+rainStrength*0.64)*WAVE_HEIGHT;
#ifdef WADING
    if (dist<4.0 && wadingSpeed>0.005 && abs(n.y)>0.8) {
        float radius = length(playerPos.xz);
        float contact = smoothstep(-1.66,-1.18,playerPos.y)*(1.0-smoothstep(0.06,0.42,playerPos.y));
        float ring = sin(10.8*radius-7.998*frameTimeCounter);
        float falloff = 1.0-smoothstep(0.2,3.4,radius);
        n.xz += 0.115*wadingSpeed*contact*ring*falloff*WAVE_HEIGHT*playerPos.xz/max(radius,0.15);
    }
#endif
    n = normalize(n);
    if (dot(n,incident)>0.0) n = -n;
    float facing = sat(-dot(n,incident));
    float fresnel = 0.034+0.81*fifth(1.0-facing);
    vec3 refl = reflect(incident,n);
    float sceneZ = eyeDepth(texelFetch(depthtex1,ivec2(gl_FragCoord.xy),0).r);
    float thickness = max(sceneZ*dist*gl_FragCoord.w-dist,0.0);
    float deep = 1.0-exp2(-0.37*thickness/WATER_CLARITY);
    float sky = lightLevels.y;
    vec3 sun = solarDir();
    float day = daylight(sun.y);
    float illum = (0.32+0.68*day)*sky;
    vec3 body = mix(vec3(0.046,0.408,0.404),vec3(0.026,0.111,0.182),deep);
    body *= vec3(0.77,0.80,0.82)+0.33*tint.rgb;
    body *= (0.24+illum*(0.54+0.26*visibility))+lightLevels.x*vec3(0.55,0.32,0.13);
    float opacity = 0.19+0.78*deep;
#ifdef OVERWORLD
    vec3 skyColor = skyLight(refl,sun);
    float sparkle = 0.0;
    if (isEyeInWater == 1) {
        // Snell's window narrows the sky above the diver to a cone.
        vec3 escape = refract(incident,n,1.333);
        vec3 transmitted = skyLight(escape,sun)*vec3(0.61,0.88,0.96);
        transmitted += vec3(0.83,0.97,1.0)*exp2(140.0*(sat(dot(escape,sun))-1.0));
        float cone = smoothstep(0.658,0.688,facing)*sky;
        vec3 through = mix(waterFog()*(0.83+0.25*ripple.x),transmitted,cone);
        return vec4(mist(through,playerPos,dist),0.91);
    } else {
#ifdef SOFT_CLOUDS
        skyColor = cloudLayer(skyColor,refl,sun,true);
#endif
#ifdef SHORE_REFLECTIONS
        if (refl.y > 0.005 && dist < 60.0)
            skyColor = shoreline(skyColor,refl,playerPos+n*0.07);
#endif
        skyColor *= 0.10+0.90*sky;
        float align = sat(dot(refl,keyDir()));
        float sunGlint = exp2((align-1.0)*1420.0)+0.085*exp2((align-1.0)*64.0);
        sparkle = sunGlint*visibility*sky*(1.0-rainStrength)*(0.36+1.50*day);
        fresnel = mix(0.062,1.0,fresnel);
    }
#else
    vec3 skyColor = fogColor;
    float sparkle = 0.0;
#endif
    // Convert the sum of reflected and scattered light to straight alpha for Iris.
    float a = mix(opacity,1.0,fresnel);
    vec3 color = mix(body*opacity,skyColor,fresnel)+sparkle*vec3(1.0,0.88,0.68);
    color /= max(0.01,a);
    return vec4(mist(color,playerPos,dist),a);
}
