uniform sampler2D noisetex;
vec3 skyLight(vec3 dir, vec3 sun) {
    float day = daylight(sun.y);
    float gold = dusk(sun.y);
    float height = sat(dir.y);
    vec3 top = mix(vec3(0.014,0.024,0.075),vec3(0.195,0.435,0.760),day);
    top = mix(top,vec3(0.192,0.21,0.474),gold*0.88);
    top = mix(top,vec3(0.33,0.40,0.52)*(0.17+0.83*day),rainStrength);
    float mu = dot(dir,sun);
    vec3 color = mix(horizon(dir,sun),top,1.0-exp2(-height*4.2));
    float sunHalo = fifth(sat(mu));
    vec3 bright = vec3(1.0,0.595,0.293)*(0.068*sunHalo+0.223*square(square(sunHalo)));
    color += bright * smoothstep(-0.18,0.18,sun.y)*(1.0-rainStrength);
    color += vec3(0.16,0.24,0.36)*square(square(fifth(sat(-mu))))*(1.0-day)*(1.0-rainStrength);
    return color;
}

#ifdef SOFT_CLOUDS
// Tile stores an octave sum. A second sample toward the sun approximates self-shadowing.
vec3 cloudLayer(vec3 color, vec3 dir, vec3 sun, bool mirror) {
    if (dir.y < 0.015) return color;
    vec2 uv = (dir.xz/(dir.y+0.06))*0.30 + cameraPosition.xz*0.00118;
    uv += frameTimeCounter*vec2(0.00122,0.000488);
    float cloud = texture(noisetex,uv).r;
    float cover;
    float lit;
#ifdef CLOUD_DEPTH
    if (!mirror) {
        // Four slices of a shallow cloud bank. Trace the upper edge farther
        // along the view ray. Softer density at the crown rounds the outline.
        vec2 strideUV = 0.022*dir.xz/(dir.y+0.125);
        vec2 noiseUV = uv*3.17+frameTimeCounter*0.00049;
        float peak = 0.0;
        float mass = 0.0;
        float top = 0.0;
        for (int i=0; i<4; i++) {
            float h = float(i);
            vec2 coord = uv+h*strideUV;
            float layer = texture(noisetex,coord).r;
            layer += (texture(noisetex,noiseUV+h*(strideUV*2.8+0.011)).r-0.5)*0.32;
            layer -= 0.024*h*h;
            mass += smoothstep(0.48,0.73,layer);
            top = mix(top,h,smoothstep(peak-0.038,peak+0.038,layer));
            peak = max(peak,layer);
        }
        cover = smoothstep(0.511,0.602,peak+rainStrength*0.20);
        float sunlight = texture(noisetex,uv+strideUV*top+sun.xz*0.038).r;
        lit = sat(0.72+0.13*top-0.14*mass+1.9*(peak-sunlight));
    } else
#endif
    {
        if (!mirror) cloud += (texture(noisetex,uv*3.17+frameTimeCounter*0.00049).r-0.5)*0.26;
        cover = smoothstep(0.437,0.597,cloud+rainStrength*0.17);
        lit = mirror ? 0.63 : sat(0.58+3.6*(cloud-texture(noisetex,uv+sun.xz*0.026).r)-1.6*(cloud-0.60));
    }
    cover *= smoothstep(0.02,0.137,dir.y);
    float day = daylight(sun.y);
    float gold = dusk(sun.y);
    vec3 shade = mix(vec3(0.045,0.057,0.11),vec3(0.56,0.635,0.754),day);
    vec3 light = mix(vec3(0.10,0.145,0.215),vec3(1.04,1.01,0.978),day);
    light = mix(light,vec3(1.14,0.653,0.36),gold);
    shade = mix(shade,vec3(0.48,0.35,0.455),gold);
    vec3 clouds = mix(shade,light,lit);
    clouds = mix(clouds,shade*0.77,rainStrength*0.88);
    return mix(color,clouds,cover*0.96);
}
#endif
