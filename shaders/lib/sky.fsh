#include "/lib/world.glsl"
#include "/lib/atmosphere.glsl"
uniform mat4 gbufferProjectionInverse;
uniform float viewWidth;
uniform float viewHeight;
uniform int moonPhase;
in vec4 vertexTint;

/* RENDERTARGETS: 0 */
void main() {
#ifdef OVERWORLD
    vec2 screen = 2.0*gl_FragCoord.xy / vec2(viewWidth,viewHeight)-1.0;
    vec3 dir = normalize(mat3(gbufferModelViewInverse)*(gbufferProjectionInverse*vec4(screen,1.0,1.0)).xyz);
    vec3 sun = solarDir();
    vec3 color = skyLight(dir,sun);
    float mu = dot(dir,sun);
    float clear = (1.0-rainStrength)*smoothstep(-0.05,0.015,dir.y);
    if (sun.y < 0.0 && dir.y > 0.0) {
        // Stable night stars, projected onto the upper hemisphere.
        vec2 uv = dir.xz/(0.28+dir.y)*155.0;
        vec2 id = floor(uv);
        vec3 p = fract(vec3(id.xyx)*vec3(0.1031,0.1030,0.0973));
        p += dot(p,p.yzx+33.33);
        float seed = fract((p.x+p.y)*p.z);
        float star = smoothstep(0.968,1.0,seed)*(1.0-smoothstep(0.02,0.16,length(fract(uv)-0.5)));
        color += star*clear*smoothstep(0.0,0.28,dir.y)*(1.0-daylight(sun.y))*0.80;
    }
    color += vec3(1.0,0.77,0.42)*clear*0.185/(1.0+270.0*(1.0-mu));
    color = min(color,vec3(1.0,0.975,0.91));
    color = mix(color,vec3(1.0,1.0,0.994),smoothstep(0.99895,0.99910,mu)*clear);
    if (mu < -0.9988) {
        vec3 side = normalize(cross(sun,vec3(0.0,1.0,0.0)));
        float phase = float(moonPhase)*0.785398;
        float x = dot(dir,side)*23.0;
        float z = sqrt(sat(1.0-(1.0+mu)*1058.0));
        float mask = smoothstep(-0.025,0.025,z*cos(phase)+x*sin(phase));
        color = mix(color,mix(vec3(0.115,0.163,0.25),vec3(0.89,0.94,1.0),mask),smoothstep(0.9990,0.99914,-mu)*clear);
    }
#ifdef SOFT_CLOUDS
    color = cloudLayer(color,dir,sun,false);
#endif
    if (isEyeInWater != 0) color = isEyeInWater == 1 ? waterFog() : fogColor;
    gl_FragData[0] = vec4(color*(1.0-max(blindness,darknessFactor)),1.0);
#else
    gl_FragData[0] = vertexTint;
#endif
}
