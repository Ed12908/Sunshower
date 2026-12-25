vec3 sway(vec3 pos, float id, float anchor, float sky) {
#ifdef WIND
#ifdef OVERWORLD
    if (id == 10002.0 && anchor > 0.0) {
        vec2 p = pos.xz+cameraPosition.xz;
        float gust = sin(dot(p,vec2(0.54,0.33))+frameTimeCounter*1.897);
        float wave = sin(dot(p,vec2(1.27,-0.57))+frameTimeCounter*3.0925);
        pos.xz += vec2(0.046,0.023)*(gust+0.54*wave)*(1.0+rainStrength)*sky;
    }
#endif
#endif
    return pos;
}
