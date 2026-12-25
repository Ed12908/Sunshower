#include "/lib/settings.glsl"
uniform sampler2D colortex0;
void main() {
    vec3 c = texelFetch(colortex0,ivec2(gl_FragCoord.xy),0).rgb;
#ifdef SOFT_EDGES
    // Four axial neighbours identify strong edges. Keep low-contrast texture detail.
    ivec2 p = ivec2(gl_FragCoord.xy);
    ivec2 last = textureSize(colortex0,0)-1;
    vec3 l = texelFetch(colortex0,ivec2(max(p.x-1,0),p.y),0).rgb;
    vec3 r = texelFetch(colortex0,ivec2(min(p.x+1,last.x),p.y),0).rgb;
    vec3 u = texelFetch(colortex0,ivec2(p.x,min(p.y+1,last.y)),0).rgb;
    vec3 d = texelFetch(colortex0,ivec2(p.x,max(p.y-1,0)),0).rgb;
    vec3 lum = vec3(0.25,0.6,0.15);
    vec2 delta = abs(vec2(dot(r-l,lum),dot(u-d,lum)));
    float edge = smoothstep(0.105,0.405,max(delta.x,delta.y));
    vec3 along = mix((l+r)*0.5,(u+d)*0.5,smoothstep(-0.16,0.16,delta.x-delta.y));
    c = mix(c,0.13*(l+r+u+d)+0.48*along,edge*0.57);
#endif
    c = clamp(c*EXPOSURE,0.0,1.0);
    c = mix(c,c*c*(3.0-2.0*c),0.145);
    float luma = dot(c,vec3(0.2126,0.7152,0.0722));
    c = mix(vec3(luma),c,COLOR);
    // Subtle cool blacks, amber highlights.
    c += vec3(0.0,0.006,0.014)*(1.0-luma)+vec3(0.014,0.002,-0.012)*luma;
    gl_FragData[0] = vec4(c,1.0);
}
